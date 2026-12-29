% MetroVolt 12 - simulation parameter setup (MATLAB R2018b style).
% Run from the extracted CAD package. Does not modify a Simulink model.
busCAD.root = fileparts(mfilename('fullpath'));
busCAD.parts = fullfile(busCAD.root,'parts');
busCAD.assembly = fullfile(busCAD.root,'MetroVolt_12_Assembly.step');
busCAD.body = fullfile(busCAD.parts,'BusBody.step');
busCAD.locations = readtable(fullfile(busCAD.root,'component_locations.csv'));
busCAD.joints = readtable(fullfile(busCAD.root,'joint_frames.csv'));
busCAD.wheelRadius = 0.5; % m
busCAD.wheelbase = 6; % m
busCAD.track = 2.2; % m
busCAD.wheelCenters = [3 1.1 .5; 3 -1.1 .5; -3 1.1 .5; -3 -1.1 .5];
busCAD.cornerNames = {'FL','FR','RL','RR'};
busCAD.massTotal = 15000; % assumed kg, not CAD-derived
busCAD.massBodyGroup = 14160;
busCAD.massWheel = 110;
busCAD.massCarrier = 85;
busCAD.massFrontKnuckle = 30;
busCAD.batteryCapacity = 350; % kWh
busCAD.batteryVoltage = 600; % V
busCAD.motorPowerMax = 250000; % W
busCAD.gearRatio = 10;
busCAD.propulsionEfficiency = 0.9;
for k=1:4
    busCAD.wheelFiles{k} = fullfile(busCAD.parts,['Wheel_' busCAD.cornerNames{k} '.step']);
    busCAD.carrierFiles{k} = fullfile(busCAD.parts,['Carrier_' busCAD.cornerNames{k} '.step']);
    assert(exist(busCAD.wheelFiles{k},'file')==2,'Wheel geometry missing');
    assert(exist(busCAD.carrierFiles{k},'file')==2,'Carrier geometry missing');
end
assert(exist(busCAD.body,'file')==2,'Body geometry missing');
disp('MetroVolt CAD paths and simulation assumptions loaded into busCAD.');
