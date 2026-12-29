METROVOLT   /   Electric bus simulation   /   MATLAB R2018b

Extract the entire folder. Close any models with the same names from the old
project. Open Start_MetroVolt.m and click Run. This loads busCAD and urbanCycle,
sets the working directory to scripts and opens MetroVolt_Final_Dashboard.
Open MetroVolt Instruments and use Run in Simulink. The saved stop time is
30 seconds. Set it to 240 seconds for the complete urban cycle.

Requires Simulink, Stateflow, Simscape and Simscape Multibody. Keep the CAD
folders beside the SLX files. Re-run Start_MetroVolt after restarting MATLAB
or changing the current folder, before opening another model.

MAIN FILES
scripts/MetroVolt_Final_Dashboard.slx    Main integrated model
scripts/MetroVolt_Scenic.slx             Mechanics Explorer road scene
scripts/MetroVolt_3D_Road.slx            Source used by the Lanka builder
scripts/MetroVolt_Fault_Test.slx         Earlier fault test model
scripts/MetroVolt_Dashboard.html         Standalone recorded results
models/UrbanDrivingCycle.mat             Driving input

The other four SLX files are standalone suspension and road experiments.
The saved fault test uses the earlier controller. The dashboard and road
models include the later vehicle force calculation. The old fault autosave
changed initial SOC to 15 percent and was excluded. Saved parameters remain.

SRI LANKA
After startup, enter MetroVolt_Lanka('replay') to view the recorded drive.
MetroVolt_Lanka('film') runs a new model copy and exports a video.
The renderer uses scripts/Lanka as its current folder. Run Start_MetroVolt
from the root again when returning to the dashboard.

ANALYSIS
The analysis folder holds saved plots, comparison data and MATLAB scripts.
For fresh energy results run the dashboard for 240 seconds first. Then enter
    cd(fullfile(metroRoot,'analysis'))
    Energy_Performance_Analysis
    Energy_Performance_Graphs
The suspension and road comparison scripts use their saved MAT data.
Run them separately from analysis. They close open figure windows.

ARCHIVE NOTES
Caches, autosaves, nested archives, earlier dashboard and animation builders,
temporary simulation copies, duplicate CAD exports, rendered videos and FIG
copies were omitted. Existing results are historical. Regenerate them after
model changes. The original archive retains the omitted files.
