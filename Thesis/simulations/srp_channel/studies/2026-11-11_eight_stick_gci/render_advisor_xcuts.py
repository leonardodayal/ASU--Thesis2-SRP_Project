#!/usr/bin/env pvpython
"""Render advisor-requested x-normal velocity-component cuts."""

from pathlib import Path
import argparse
import math

from paraview import servermanager
from paraview.simple import (
    Calculator,
    ColorBy,
    CreateView,
    EnSightReader,
    GetAnimationScene,
    GetColorTransferFunction,
    GetScalarBar,
    Hide,
    SaveScreenshot,
    Show,
    Slice,
    Sphere,
    Text,
    Threshold,
)
from vtk.util.numpy_support import vtk_to_numpy


# Requested planes.  Each is moved to the nearest cell centre (see
# snap_cuts), so values may be given at nominal positions such as faces.
CUT_PRESETS = {
    # Advisor request of 2026-11-25: upstream, stick start/middle/end, downstream.
    "advisor": (
        ("upstream", 1.00),
        ("start", 1.97),
        ("middle", 2.00),
        ("end", 2.03),
        ("downstream", 3.00),
    ),
    # Close-up study: adds planes just behind the sticks.
    "closeup": (
        ("upstream", 1.00),
        ("start", 1.97),
        ("middle", 2.00),
        ("near_end_upstream", 2.025),
        ("end", 2.03),
        ("near_end_downstream", 2.035),
        ("recovery_1", 2.04),
        ("recovery_2", 2.05),
        ("downstream", 3.00),
    ),
}


def cell_x(case):
    """Cell-face x coordinates of the Ensight rectilinear grid."""
    import struct
    import numpy as np

    data = (Path(case).resolve().parent / "geometry").read_bytes()
    offset = data.index(b"block rectilinear") + 80
    nx = struct.unpack("<i", data[offset:offset + 4])[0]
    return np.frombuffer(data, "<f4", nx, offset + 12).astype(float)


def snap_cuts(cuts, faces):
    """Move each cut to its nearest cell centre; drop cuts sharing a cell.

    Cell data are constant per cell, so two planes in one cell would show
    identical images under different labels, and a plane on a face shows an
    arbitrary side.
    """
    import numpy as np

    centres = 0.5 * (faces[:-1] + faces[1:])
    snapped, used = [], {}
    for label, requested in cuts:
        cell = int(np.argmin(np.abs(centres - requested)))
        if cell in used:
            print(f"skip {label}: x={requested:g} samples the same cell as {used[cell]} "
                  f"[{faces[cell]:.5f}, {faces[cell + 1]:.5f}]")
            continue
        used[cell] = label
        snapped.append((label, requested, float(centres[cell]), float(faces[cell]), float(faces[cell + 1])))
    return snapped


def leaf_datasets(data):
    if data.IsA("vtkCompositeDataSet"):
        iterator = data.NewIterator()
        iterator.InitTraversal()
        while not iterator.IsDoneWithTraversal():
            yield iterator.GetCurrentDataObject()
            iterator.GoToNextItem()
    else:
        yield data


def scalar_range(proxy, array_name):
    minimum = math.inf
    maximum = -math.inf
    fetched = servermanager.Fetch(proxy)
    for leaf in leaf_datasets(fetched):
        for attributes in (leaf.GetCellData(), leaf.GetPointData()):
            array = attributes.GetArray(array_name)
            if array is None:
                continue
            values = vtk_to_numpy(array)
            finite = values[~(values != values)]
            if finite.size:
                minimum = min(minimum, float(finite.min()))
                maximum = max(maximum, float(finite.max()))
    if not math.isfinite(minimum) or not math.isfinite(maximum):
        raise RuntimeError(f"No finite {array_name} values found")
    return minimum, maximum


def new_view():
    view = CreateView("RenderView")
    view.ViewSize = [1200, 1000]
    view.Background = [1.0, 1.0, 1.0]
    view.OrientationAxesVisibility = 1
    view.CameraParallelProjection = 1
    view.AxesGrid.Visibility = 1
    view.AxesGrid.ShowGrid = 1
    view.AxesGrid.ShowTicks = 1
    view.AxesGrid.GridColor = [0.75, 0.75, 0.75]
    view.AxesGrid.XTitle = "x"
    view.AxesGrid.YTitle = "y"
    view.AxesGrid.ZTitle = "z"
    return view


def set_x_normal_camera(view, x_position):
    view.CameraPosition = [x_position - 2.0, 0.0, 0.0]
    view.CameraFocalPoint = [x_position, 0.0, 0.0]
    view.CameraViewUp = [0.0, 0.0, 1.0]
    view.CameraParallelScale = 0.53


def make_slices(source, cuts):
    slices = []
    for label, _, x_position, _, _ in cuts:
        cut = Slice(Input=source)
        cut.SliceType = "Plane"
        cut.SliceType.Origin = [x_position, 0.0, 0.0]
        cut.SliceType.Normal = [1.0, 0.0, 0.0]
        cut.UpdatePipeline()
        slices.append((label, x_position, cut))
    return slices


def combined_range(slices, array_name):
    ranges = [scalar_range(cut, array_name) for _, _, cut in slices]
    return min(value[0] for value in ranges), max(value[1] for value in ranges)


def render_set(slices, array_name, title, value_range, output):
    output.mkdir(parents=True, exist_ok=True)
    lut = GetColorTransferFunction(array_name)
    lut.ApplyPreset("Cool to Warm", True)
    lut.RescaleTransferFunction(*value_range)

    for index, (label, x_position, cut) in enumerate(slices, start=1):
        view = new_view()
        display = Show(cut, view)
        display.Representation = "Surface"
        display.InterpolateScalarsBeforeMapping = 0
        ColorBy(display, ("CELLS", array_name))
        display.LookupTable = lut
        lut.RescaleTransferFunction(*value_range)
        display.SetScalarBarVisibility(view, True)

        scalar_bar = GetScalarBar(lut, view)
        scalar_bar.Title = title
        scalar_bar.ComponentTitle = ""

        caption = Text()
        caption.Text = f"{label.replace('_', ' ').capitalize()} cut: x = {x_position:.4f} (cell centre)"
        caption_display = Show(caption, view)
        caption_display.WindowLocation = "Upper Left Corner"
        caption_display.FontSize = 22
        caption_display.Color = [0.0, 0.0, 0.0]

        origin = Sphere(Center=[x_position, 0.0, 0.0], Radius=0.006)
        origin_display = Show(origin, view)
        origin_display.Representation = "Surface"
        origin_display.AmbientColor = [0.85, 0.0, 0.0]
        origin_display.DiffuseColor = [0.85, 0.0, 0.0]

        origin_label = Text()
        origin_label.Text = "red marker: (y, z) = (0, 0)"
        origin_label_display = Show(origin_label, view)
        origin_label_display.WindowLocation = "Lower Left Corner"
        origin_label_display.FontSize = 18
        origin_label_display.Color = [0.0, 0.0, 0.0]

        set_x_normal_camera(view, x_position)
        filename = f"{index:02d}_{label}_x_{x_position:.4f}_{array_name}.png"
        SaveScreenshot(
            str(output / filename),
            view,
            ImageResolution=[1200, 1000],
            TransparentBackground=0,
        )
        Hide(cut, view)


def interior_cells(source):
    interior = Threshold(Input=source)
    interior.Scalars = ["CELLS", "wall_vf"]
    # Retain only fully fluid cells.  A 0.5 cutoff includes immersed-boundary
    # cut cells, whose stored velocity is not an interior-fluid contour value.
    interior.LowerThreshold = 0.999999
    interior.UpperThreshold = 1.0
    interior.UpdatePipeline()
    return interior


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("case", type=Path, help="Path to nga.case")
    parser.add_argument("output", type=Path, help="Screenshot output directory")
    parser.add_argument("--cuts", choices=sorted(CUT_PRESETS), default="advisor",
                        help="plane preset (default: the five advisor planes)")
    args = parser.parse_args()
    cuts = snap_cuts(CUT_PRESETS[args.cuts], cell_x(args.case))
    args.output.mkdir(parents=True, exist_ok=True)

    reader = EnSightReader(CaseFileName=str(args.case.resolve()))
    reader.CellArrays = ["velocity", "wall_vf", "porous_mask"]
    final_time = reader.TimestepValues[-1] if reader.TimestepValues else 0.0
    animation = GetAnimationScene()
    animation.UpdateAnimationUsingDataTimeSteps()
    animation.AnimationTime = final_time
    reader.UpdatePipeline(time=final_time)

    interior = interior_cells(reader)

    velocity_x = Calculator(Input=interior)
    velocity_x.AttributeType = "Cell Data"
    velocity_x.ResultArrayName = "velocity_x"
    velocity_x.Function = "velocity_X"
    velocity_x.UpdatePipeline(time=final_time)

    velocity_y = Calculator(Input=interior)
    velocity_y.AttributeType = "Cell Data"
    velocity_y.ResultArrayName = "velocity_y"
    velocity_y.Function = "velocity_Y"
    velocity_y.UpdatePipeline(time=final_time)

    x_slices = make_slices(velocity_x, cuts)
    y_slices = make_slices(velocity_y, cuts)
    porous_slices = make_slices(interior, cuts)

    x_range = combined_range(x_slices, "velocity_x")
    y_minimum, y_maximum = combined_range(y_slices, "velocity_y")
    y_extent = max(abs(y_minimum), abs(y_maximum))
    y_range = (-y_extent, y_extent)

    render_set(x_slices, "velocity_x", "x velocity", x_range, args.output / "velocity_x")
    render_set(y_slices, "velocity_y", "y velocity", y_range, args.output / "velocity_y")
    render_set(
        porous_slices,
        "porous_mask",
        "porous volume fraction",
        (0.0, 1.0),
        args.output / "porous_mask",
    )

    print(f"final time: {final_time:g}")
    print(f"x-velocity shared range: [{x_range[0]:.12g}, {x_range[1]:.12g}]")
    print(f"y-velocity shared range: [{y_range[0]:.12g}, {y_range[1]:.12g}]")
    for label, requested, x_position, lower, upper in cuts:
        print(f"cut {label}: requested x={requested:g}, rendered x={x_position:.6g} "
              f"(cell {lower:.6g} to {upper:.6g})")


if __name__ == "__main__":
    main()
