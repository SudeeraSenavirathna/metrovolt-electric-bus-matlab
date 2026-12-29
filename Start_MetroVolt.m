% Run this script from the MATLAB Editor after extracting the full project.
metroRoot = fileparts(mfilename('fullpath'));
cd(fullfile(metroRoot,'scripts'));
addpath(pwd,fullfile(pwd,'parts'),fullfile(pwd,'RoadCAD_V2'),fullfile(pwd,'Lanka'));
setup_bus_parameters
load(fullfile(metroRoot,'models','UrbanDrivingCycle.mat'),'urbanCycle');
assert(isequal(size(urbanCycle),[12 2]),'Unexpected urban driving cycle.');
open_system('MetroVolt_Final_Dashboard.slx');
disp('Open MetroVolt Instruments and press Run. Use 240 s for the urban cycle.');
