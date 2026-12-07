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


CUTS = (
    ("upstream", 1.000001),
    ("start", 1.97),
    ("middle", 2.00),
    ("near_end_upstream", 2.025),
    ("end", 2.03),
    ("near_end_downstream", 2.035),
    ("recovery_1", 2.04),
    ("recovery_2", 2.05),
    ("downstream", 2.999999),
)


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


def make_slices(source):
    slices = []
    for label, x_position in CUTS:
        cut = Slice(Input=source)
        cut.SliceType = "Plane"
        cut.SliceType.Origin = [x_position, 0.5, 0.5]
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
        caption.Text = f"{label.replace('_', ' ').capitalize()} cut: x = {x_position:.3f}"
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
        filename = f"{index:02d}_{label}_x_{x_position:.3f}_{array_name}.png"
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
    args = parser.parse_args()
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

    x_slices = make_slices(velocity_x)
    y_slices = make_slices(velocity_y)
    porous_slices = make_slices(interior)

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
    for label, x_position in CUTS:
        print(f"cut {label}: x={x_position:.3f}")


if __name__ == "__main__":
    main()
