# README_DATA.md
Last update: 2026-12-23 by Sean Brennan (drafted with Claude)

## Description

This folder holds small maps, saved so that the test scripts always use the same ones. Each file holds a structure array of polytopes made with the MapGenClass library.

| File | What it holds | Used by |
|---|---|---|
| DATA_fcn_VGraph_addObstacle_polytopeMapForTesting.mat | `polytopes` | script_test_fcn_VGraph_addObstacle |
| DATA_fcn_VGraph_removeObstacle_polytopeMapForTesting.mat | `polytopes` | script_test_fcn_VGraph_removeObstacle |
| DATA_testing_fcn_VGraph_findEdgeWeights.mat | `polytopes`, `pointsWithData`, `gapSize` | nothing at present: script_test_fcn_VGraph_findEdgeWeights has the line that loads it turned off, and makes its map anew |

The menu of script_demo_VGraph also writes `answersSoFar_VGraph_demo.mat` here, to remember which demos were shown. Git ignores that file.

## Getting Started

Run script_demo_VGraph once: it puts this folder on the MATLAB path, and the test scripts then find the files by name. See the main README.md for the install steps.

The test scripts read these files and never write them.
