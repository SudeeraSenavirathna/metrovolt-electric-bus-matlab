%% MetroVolt Electric Bus - Energy Performance Analysis

clc;

%% Battery Parameters
batteryCapacity = 350;      % kWh
initialSOC = 90;            % %
minimumSOC = 10;            % %

%% Extract Simulation Data
distance = bus_distance.Data(:);
soc = bus_soc.Data(:);
energy = bus_energy.Data(:);

electricalPower = bus_electrical_power.Data(:);
recoveredPower = bus_recovered_power.Data(:);
netPower = bus_net_power.Data(:);

%% Simulation Duration
t = bus_distance.Time(:);
duration = t(end) - t(1);

%% Distance Calculation
distanceKm = (distance(end) - distance(1))/1000;

%% Energy Calculations
grossEnergy = trapz(bus_electrical_power.Time(:), ...
    electricalPower)/3600;

recoveredEnergy = trapz(bus_recovered_power.Time(:), ...
    recoveredPower)/3600;

netEnergy = energy(end) - energy(1);

calculatedNetEnergy = trapz(bus_net_power.Time(:), ...
    netPower)/3600;

%% Energy Performance
assert(distanceKm > 0 && netEnergy > 0 && grossEnergy > 0, ...
    'Check distance and energy signals.');

energyPerKm = netEnergy/distanceKm;

recoveryPercentage = ...
    (recoveredEnergy/grossEnergy)*100;

averageSpeed = distanceKm/(duration/3600);

%% Battery Performance
finalSOC = soc(end);
socReduction = soc(1) - finalSOC;

%% Estimated Driving Range
fullRange = batteryCapacity/energyPerKm;

usableEnergy = batteryCapacity * ...
    (initialSOC-minimumSOC)/100;

usableRange = usableEnergy/energyPerKm;

%% Energy Balance Validation
balanceError = abs(grossEnergy - ...
    recoveredEnergy - netEnergy);

%% Display Results
fprintf('\n========================================\n');
fprintf(' METROVOLT ENERGY PERFORMANCE REPORT\n');
fprintf('========================================\n');

fprintf('Simulation Duration: %.2f s\n', duration);
fprintf('Distance: %.4f km\n', distanceKm);
fprintf('Average Speed: %.2f km/h\n', averageSpeed);

fprintf('\n--- ENERGY PERFORMANCE ---\n');

fprintf('Gross Energy: %.4f kWh\n', grossEnergy);
fprintf('Recovered Energy: %.4f kWh\n', recoveredEnergy);
fprintf('Net Energy: %.4f kWh\n', netEnergy);
fprintf('Integrated Net Energy: %.4f kWh\n', calculatedNetEnergy);
fprintf('Consumption: %.4f kWh/km\n', energyPerKm);
fprintf('Recovered/Gross Energy: %.2f %%\n', recoveryPercentage);

fprintf('\n--- BATTERY PERFORMANCE ---\n');

fprintf('Initial SOC: %.4f %%\n', soc(1));
fprintf('Final SOC: %.4f %%\n', finalSOC);
fprintf('SOC Drop: %.4f percentage points\n', socReduction);

fprintf('\n--- ESTIMATED RANGE ---\n');

fprintf('Full Range: %.2f km\n', fullRange);
fprintf('Usable Range: %.2f km\n', usableRange);

fprintf('\n--- VALIDATION ---\n');

fprintf('Energy Balance Error: %.6f kWh\n', balanceError);

fprintf('========================================\n');

%% Save Results
save('Integrated_Energy_Results.mat', ...
    'grossEnergy','recoveredEnergy','netEnergy', ...
    'energyPerKm','recoveryPercentage', ...
    'averageSpeed','finalSOC','socReduction', ...
    'fullRange','usableRange','balanceError', ...
    'distanceKm','calculatedNetEnergy');