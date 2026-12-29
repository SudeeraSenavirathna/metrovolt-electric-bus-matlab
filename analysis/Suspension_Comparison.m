clc;
close all;

% Load simulation results
load('Baseline_Suspension.mat');
load('Soft_Suspension.mat');
load('Firm_Suspension.mat');

% Create figure
figure('Color','w','Position',[100 100 1200 750]);

% Body acceleration comparison
subplot(2,2,[1 2]);

plot(soft.time,soft.acceleration,...
    'g','LineWidth',1.5);
hold on;

plot(baseline.time,baseline.acceleration,...
    'b','LineWidth',1.5);

plot(firm.time,firm.acceleration,...
    'r','LineWidth',1.5);

grid on;
grid minor;

xlabel('Time (s)');
ylabel('Acceleration (m/s^2)');
title('Electric Bus - Vertical Body Acceleration');

legend('Soft','Baseline','Firm',...
    'Location','northeast');

set(gca,'FontSize',11);
xlim([0 5]);

% RMS acceleration comparison
subplot(2,2,3);

RMS = [soft.rms_acc baseline.rms_acc firm.rms_acc];

b = bar(RMS,0.6);
b.FaceColor = 'flat';

b.CData = [0.15 0.65 0.35;
           0.15 0.45 0.85;
           0.85 0.25 0.25];

set(gca,'XTick',1:3,...
    'XTickLabel',{'Soft','Baseline','Firm'});

ylabel('RMS Acceleration (m/s^2)');
title('RMS Acceleration Comparison');

grid on;
ylim([0 0.8]);

for i = 1:3
    text(i,RMS(i)+0.025,...
        sprintf('%.4f',RMS(i)),...
        'HorizontalAlignment','center',...
        'FontWeight','bold');
end

% Peak acceleration comparison
subplot(2,2,4);

Peak = [soft.peak_acc baseline.peak_acc firm.peak_acc];

b = bar(Peak,0.6);
b.FaceColor = 'flat';

b.CData = [0.15 0.65 0.35;
           0.15 0.45 0.85;
           0.85 0.25 0.25];

set(gca,'XTick',1:3,...
    'XTickLabel',{'Soft','Baseline','Firm'});

ylabel('Peak Acceleration (m/s^2)');
title('Peak Acceleration Comparison');

grid on;
ylim([0 2.8]);

for i = 1:3
    text(i,Peak(i)+0.08,...
        sprintf('%.4f',Peak(i)),...
        'HorizontalAlignment','center',...
        'FontWeight','bold');
end

% Save high-resolution image
print(gcf,'Suspension_Performance_Comparison',...
    '-dpng','-r300');

savefig('Suspension_Performance_Comparison.fig');

disp('Comparison graphs generated successfully.');