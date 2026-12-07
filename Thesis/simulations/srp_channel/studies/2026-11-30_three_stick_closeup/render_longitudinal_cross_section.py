#!/usr/bin/env pvpython
"""Render the mature three-stick x-y cross-section with solid walls visible."""

from pathlib import Path
import argparse

from paraview import servermanager
from paraview.simple import (
    Calculator,
    Contour,
    CellDatatoPointData,
    ColorBy,
    CreateView,
    EnSightReader,
    GetAnimationScene,
    GetColorTransferFunction,
    GetScalarBar,
    SaveScreenshot,
    Show,
    Slice,
    StreamTracer,
    Threshold,
)
from vtk.util.numpy_support import vtk_to_numpy


def scalar_range(proxy, array_name):
    fetched = servermanager.Fetch(proxy)
    arrays = []
    iterator = fetched.NewIterator() if fetched.IsA("vtkCompositeDataSet") else None
    if iterator:
        iterator.InitTraversal()
        while not iterator.IsDoneWithTraversal():
            leaf = iterator.GetCurrentDataObject()
            array = leaf.GetCellData().GetArray(array_name)
            if array is not None:
                arrays.append(vtk_to_numpy(array))
            iterator.GoToNextItem()
    else:
        array = fetched.GetCellData().GetArray(array_name)
        if array is not None:
            arrays.append(vtk_to_numpy(array))
    if not arrays:
        raise RuntimeError(f"No {array_name} values found")
    return min(float(a.min()) for a in arrays), max(float(a.max()) for a in arrays)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("case", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)

    reader = EnSightReader(CaseFileName=str(args.case.resolve()))
    reader.CellArrays = ["velocity", "wall_vf", "porous_mask"]
    final_time = reader.TimestepValues[-1] if reader.TimestepValues else 0.0
    scene = GetAnimationScene()
    scene.UpdateAnimationUsingDataTimeSteps()
    scene.AnimationTime = final_time
    reader.UpdatePipeline(time=final_time)

    fluid = Threshold(Input=reader)
    fluid.Scalars = ["CELLS", "wall_vf"]
    fluid.LowerThreshold = 0.999999
    fluid.UpperThreshold = 1.0

    ux = Calculator(Input=fluid)
    ux.AttributeType = "Cell Data"
    ux.ResultArrayName = "velocity_x"
    ux.Function = "velocity_X"

    fluid_cut = Slice(Input=ux)
    fluid_cut.SliceType = "Plane"
    fluid_cut.SliceType.Origin = [2.0, 0.0, 0.0]
    fluid_cut.SliceType.Normal = [0.0, 0.0, 1.0]
    fluid_cut.UpdatePipeline(time=final_time)

    walls = Threshold(Input=reader)
    walls.Scalars = ["CELLS", "wall_vf"]
    walls.LowerThreshold = 0.0
    walls.UpperThreshold = 0.999999
    wall_cut = Slice(Input=walls)
    wall_cut.SliceType = "Plane"
    wall_cut.SliceType.Origin = [2.0, 0.0, 0.0]
    wall_cut.SliceType.Normal = [0.0, 0.0, 1.0]
    wall_cut.UpdatePipeline(time=final_time)

    value_range = scalar_range(fluid_cut, "velocity_x")
    view = CreateView("RenderView")
    view.ViewSize = [1600, 900]
    view.Background = [1.0, 1.0, 1.0]
    view.CameraParallelProjection = 1
    view.CameraPosition = [2.0, 0.0, 3.0]
    view.CameraFocalPoint = [2.0, 0.0, 0.0]
    view.CameraViewUp = [0.0, 1.0, 0.0]
    view.CameraParallelScale = 0.285
    view.OrientationAxesVisibility = 1
    view.AxesGrid.Visibility = 1
    view.AxesGrid.ShowGrid = 0
    view.AxesGrid.ShowTicks = 1
    view.AxesGrid.XTitle = "x"
    view.AxesGrid.YTitle = "y"
    view.AxesGrid.ZTitle = "z"

    display = Show(fluid_cut, view)
    display.Representation = "Surface"
    ColorBy(display, ("CELLS", "velocity_x"))
    lut = GetColorTransferFunction("velocity_x")
    lut.ApplyPreset("Cool to Warm", True)
    lut.RescaleTransferFunction(*value_range)
    display.LookupTable = lut
    display.SetScalarBarVisibility(view, True)
    bar = GetScalarBar(lut, view)
    bar.Title = "x velocity"
    bar.ComponentTitle = ""

    wall_display = Show(wall_cut, view)
    wall_display.Representation = "Surface"
    ColorBy(wall_display, None)
    wall_display.AmbientColor = [0.18, 0.18, 0.18]
    wall_display.DiffuseColor = [0.18, 0.18, 0.18]

    porous_points = CellDatatoPointData(Input=reader)
    porous_cut = Slice(Input=porous_points)
    porous_cut.SliceType = "Plane"
    porous_cut.SliceType.Origin = [2.0, 0.0, 0.0]
    porous_cut.SliceType.Normal = [0.0, 0.0, 1.0]
    outline = Contour(Input=porous_cut)
    outline.ContourBy = ["POINTS", "porous_mask"]
    outline.Isosurfaces = [0.5]
    outline.UpdatePipeline(time=final_time)
    outline_display = Show(outline, view)
    ColorBy(outline_display, None)
    outline_display.AmbientColor = [0.0, 0.0, 0.0]
    outline_display.DiffuseColor = [0.0, 0.0, 0.0]
    outline_display.LineWidth = 3.0

    # Integrate the in-plane velocity on the z=0 fluid slice. These are
    # projected 2-D streamlines, not full three-dimensional trajectories.
    points = CellDatatoPointData(Input=fluid_cut)
    projected = Calculator(Input=points)
    projected.ResultArrayName = "velocity_xy"
    projected.Function = "velocity_X*iHat + velocity_Y*jHat"
    lines = StreamTracer(Input=projected, SeedType="Line")
    lines.Vectors = ["POINTS", "velocity_xy"]
    lines.SeedType.Point1 = [1.52, -0.18, 0.0]
    lines.SeedType.Point2 = [1.52, 0.18, 0.0]
    lines.SeedType.Resolution = 30
    lines.MaximumStreamlineLength = 2.0
    lines.UpdatePipeline(time=final_time)
    line_display = Show(lines, view)
    ColorBy(line_display, None)
    line_display.AmbientColor = [1.0, 1.0, 1.0]
    line_display.DiffuseColor = [1.0, 1.0, 1.0]
    line_display.LineWidth = 2.0

    SaveScreenshot(
        str(args.output),
        view,
        ImageResolution=[1600, 900],
        TransparentBackground=0,
    )
    print(f"final time: {final_time:g}")
    print(f"x-velocity range: [{value_range[0]:.12g}, {value_range[1]:.12g}]")


if __name__ == "__main__":
    main()
