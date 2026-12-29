clc;
close all;

% Load simulation results
load('Soft_Suspension.mat','soft');
load('Pothole_Performance.mat','pothole');
load('Uneven_Road_Performance.mat','uneven');

% Road condition names
names = {'Speed Breaker','Pothole','Uneven Road'};

% Graph colours
colors = [0.15 0.45 0.85;
          0.85 0.25 0.25;
          0.15 0.65 0.35];

% Create figure
figure('Color','w',...
    'Position',[100 100 1200 800]);

% Acceleration comparison
subplot(2,2,[1 2]);

plot(soft.time,soft.acceleration,...
    'Color',colors(1,:),'LineWidth',1.5);

hold on;

plot(pothole.time,pothole.acceleration,...
    'Color',colors(2,:),'LineWidth',1.5);

plot(uneven.time,uneven.acceleration,...
    'Color',colors(3,:),'LineWidth',1.5);

grid on;
grid minor;

xlabel('Time (s)');
ylabel('Acceleration (m/s^2)');
title('Electric Bus - Road Disturbance Response');

legend(names,'Location','northeast');

xlim([0 5]);
ylim([-3.5 3]);

set(gca,'FontSize',11);

% RMS acceleration
subplot(2,2,3);

RMS = [soft.rms_acc,...
       pothole.rms_acc,...
       uneven.rms_acc];

b = bar(RMS,0.6);
b.FaceColor = 'flat';
b.CData = colors;

set(gca,'XTick',1:3,'XTickLabel',names);

ylabel('RMS Acceleration (m/s^2)');
title('RMS Acceleration Comparison');

grid on;
ylim([0 0.55]);

for i = 1:3
    text(i,RMS(i)+0.015,...
        sprintf('%.4f',RMS(i)),...
        'HorizontalAlignment','center',...
        'FontWeight','bold');
end

% Peak acceleration
subplot(2,2,4);

Peak = [soft.peak_acc,...
        pothole.peak_acc,...
        uneven.peak_acc];

b = bar(Peak,0.6);
b.FaceColor = 'flat';
b.CData = colors;

set(gca,'XTick',1:3,'XTickLabel',names);

ylabel('Peak Acceleration (m/s^2)');
title('Peak Acceleration Comparison');

grid on;
ylim([0 3.3]);

for i = 1:3
    text(i,Peak(i)+0.08,...
        sprintf('%.4f',Peak(i)),...
        'HorizontalAlignment','center',...
        'FontWeight','bold');
end

% Save high-resolution graph
print(gcf,'Road_Performance_Comparison',...
    '-dpng','-r300');

savefig('Road_Performance_Comparison.fig');

disp('Road performance comparison completed.');