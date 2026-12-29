# MetroVolt | Electric bus simulation

An electric bus simulation built with MATLAB R2018b, Simulink, Stateflow and Simscape Multibody. The model combines speed control, regenerative braking, battery monitoring, suspension dynamics and fault handling.

[Run the model](#run-the-model) · [Energy results](#recorded-urban-cycle) · [Suspension](#suspension-comparison) · [Project guide](#project-guide)

**Without MATLAB** — Open [MetroVolt_Dashboard.html](scripts/MetroVolt_Dashboard.html) in a browser from the extracted project to explore recorded results.

## Run the model

**Requirements** — MATLAB R2018b, Simulink, Stateflow, Simscape and Simscape Multibody.

1. Download and extract the repository or clone it. Keep all folders together.
2. In MATLAB, open [Start_MetroVolt.m](Start_MetroVolt.m) and click **Run**. The script sets up the CAD paths and loads the urban driving cycle.
3. Open **MetroVolt Instruments** in the dashboard model. Set the stop time to `240` seconds and start the simulation.

If MATLAB reports that `urbanCycle` or `busCAD` is missing, rerun the startup script from the project root. It loads [the driving cycle](models/UrbanDrivingCycle.mat) and runs [the CAD setup](scripts/setup_bus_parameters.m).

## Road replay

For a recorded animation, run `MetroVolt_Lanka('replay')` after startup. The Sri Lanka scene uses prescribed steering and curves. Traffic and hills are visual elements. The road profiles drive the suspension inputs.

Use `MetroVolt_Lanka('film')` to run a model copy and export a video. The renderer changes the working folder, so rerun the startup script before returning to the dashboard.

## How the model works

The speed controller compares the urban driving cycle with the measured bus speed and requests a driving or braking force. The electric powertrain limits motor power to 250 kW. During deceleration, the braking system divides braking demand between regenerative and friction braking. The battery model tracks net energy use.

The multibody model uses front and rear road profiles to calculate tyre contact forces at each wheel. Open **MetroVolt Instruments** to monitor speed, battery charge, recovered power, suspension travel and fault indicators.

## Recorded urban cycle

Regenerative braking recovered **6.43%** of the 2.4741 kWh drawn during this simulated drive.

| Measurement | Simulation result |
|---|---:|
| Duration | 240 s |
| Distance | 1.871 km |
| Net energy | 2.315 kWh |
| Consumption | 1.2373 kWh/km |
| Recovered energy | 0.1592 kWh |
| Final state of charge | 89.34% |

These historical figures describe one simulated cycle. The estimated 226 km usable range assumes the same consumption over 80% of a 350 kWh pack. Real-world range and safety performance have not been validated.

![Energy performance during the simulated urban cycle](analysis/Energy_Performance_Analysis.png)

### Reproduce the energy analysis

After the 240-second dashboard run, enter these commands in the same MATLAB session.

```matlab
cd(fullfile(metroRoot,'analysis'))
Energy_Performance_Analysis
Energy_Performance_Graphs
```

## Suspension comparison

For the same simulated road input, the soft setup reduced root mean square (RMS) seat acceleration by **22%** compared with the baseline.

| Setup | RMS seat acceleration |
|---|---:|
| Soft | 0.4186 m/s² |
| Baseline | 0.5365 m/s² |
| Firm | 0.6452 m/s² |

![Seat acceleration for three suspension settings](analysis/Suspension_Performance_Comparison.png)

Run [Suspension_Comparison.m](analysis/Suspension_Comparison.m) from the analysis folder to reproduce the comparison using saved data. The script closes open figures.

## Fault handling

The [fault experiment](scripts/MetroVolt_Fault_Test.slx) uses an earlier controller. Its Stateflow chart switches between normal, limp and fault modes. The battery warning activates at 20% charge or below. With no active fault, the controller enters limp mode at 10% or below. An overcurrent fault takes priority.

## Project guide

- [Startup and analysis instructions](README.txt)
- [Simulink models and CAD components](scripts/)
- [Suspension comparisons and energy plots](analysis/)
- [Urban driving cycle](models/)
- [Sri Lanka replay](scripts/Lanka/)

The project is a simulation prototype. Use the separate fault model for experiments. See the startup notes for differences between the model versions.
