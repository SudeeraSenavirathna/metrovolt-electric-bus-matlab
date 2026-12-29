%% MetroVolt Electric Bus - Energy Performance Graphs

clc;

%% Extract Data
t1 = bus_electrical_power.Time(:);
t2 = bus_net_power.Time(:);
t3 = bus_recovered_power.Time(:);
t4 = bus_soc.Time(:);
t5 = bus_energy.Time(:);

Pe = bus_electrical_power.Data(:);
Pn = bus_net_power.Data(:);
Pr = bus_recovered_power.Data(:);
SOC = bus_soc.Data(:);
E = bus_energy.Data(:);

%% Load Calculated Results
load('Integrated_Energy_Results.mat');

%% Colour Configuration
blue   = [0.12 0.42 0.78];
green  = [0.10 0.65 0.35];
red    = [0.85 0.25 0.25];
orange = [0.95 0.55 0.10];
purple = [0.50 0.25 0.75];

%% Create Figure
figure('Color','w', ...
    'Position',[50 50 1400 850]);

%% 1. Electrical and Net Battery Power
subplot(3,2,1);

plot(t1,Pe,'Color',blue,'LineWidth',1.8);
hold on;
plot(t2,Pn,'Color',red,'LineWidth',1.5);

grid on;
grid minor;

xlabel('Time (s)');
ylabel('Power (kW)');
title('Electrical and Net Battery Power');

legend('Electrical Power','Net Battery Power', ...
    'Location','best');

set(gca,'FontSize',11);

%% 2. Regenerative Braking Power
subplot(3,2,2);

area(t3,Pr,'FaceColor',green, ...
    'EdgeColor',green,'FaceAlpha',0.4);

grid on;
grid minor;

xlabel('Time (s)');
ylabel('Recovered Power (kW)');
title('Regenerative Braking Power');

set(gca,'FontSize',11);

%% 3. Battery SOC
subplot(3,2,3);

plot(t4,SOC,'Color',green,'LineWidth',2);

grid on;
grid minor;

xlabel('Time (s)');
ylabel('SOC (%)');
title('Battery State of Charge');

set(gca,'FontSize',11);

%% 4. Cumulative Energy
subplot(3,2,4);

grossCumulative = cumtrapz(t1,Pe)/3600;
regenCumulative = cumtrapz(t3,Pr)/3600;

plot(t1,grossCumulative, ...
    'Color',blue,'LineWidth',1.8);

hold on;

plot(t5,E-E(1), ...
    'Color',purple,'LineWidth',1.8);

plot(t3,regenCumulative, ...
    'Color',green,'LineWidth',1.8);

grid on;
grid minor;

xlabel('Time (s)');
ylabel('Energy (kWh)');
title('Cumulative Energy Consumption');

legend('Gross Energy','Net Energy', ...
    'Recovered Energy','Location','best');

set(gca,'FontSize',11);

%% 5. Energy Comparison
subplot(3,2,5);

values = [grossEnergy recoveredEnergy netEnergy];

b = bar(values,0.55);
b.FaceColor = 'flat';
b.CData = [blue; green; purple];

set(gca,'XTick',1:3, ...
    'XTickLabel',{'Gross','Recovered','Net'});

ylabel('Energy (kWh)');
title('Energy Comparison');

ylim([0 max(values)*1.25]);

grid on;

for i = 1:3
    text(i,values(i)+0.05, ...
        sprintf('%.4f',values(i)), ...
        'HorizontalAlignment','center', ...
        'FontWeight','bold');
end

set(gca,'FontSize',11);

%% 6. Estimated Driving Range
subplot(3,2,6);

ranges = [fullRange usableRange];

b = bar(ranges,0.45);
b.FaceColor = 'flat';
b.CData = [blue; orange];

set(gca,'XTick',1:2, ...
    'XTickLabel',{'Full (100-0%)','Usable (90-10%)'});

ylabel('Range (km)');
title('Estimated Driving Range');

ylim([0 max(ranges)*1.25]);

grid on;

for i = 1:2
    text(i,ranges(i)+5, ...
        sprintf('%.2f km',ranges(i)), ...
        'HorizontalAlignment','center', ...
        'FontWeight','bold');
end

set(gca,'FontSize',11);

%% Main Title
sgtitle('MetroVolt Electric Bus - Energy Performance Analysis', ...
    'FontSize',17,'FontWeight','bold');

%% Save Figure
savefig('Energy_Performance_Analysis.fig');

print(gcf,'Energy_Performance_Analysis.png', ...
    '-dpng','-r300');

disp('Energy performance graphs saved successfully.');