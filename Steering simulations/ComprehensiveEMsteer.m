clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'



%Uniform Distribution
data_Uni_U=load("Uni_EM_U.mat");
data_Uni_V=load("Uni_EM_V.mat");

%Linear Distribution
data_Linear_U=load("Lin_EM_U.mat");
data_Linear_V=load("Lin_EM_V.mat");

%Cross-Linear Distribution
data_CrossLinear_U=load("CrossLin_EM_U.mat");
data_CrossLinear_V=load("CrossLin_EM_V.mat");

%Y-shaped Distribution
data_Yshaped_U=load("Yshaped_EM_U.mat");
data_Yshaped_V=load("Yshaped_EM_V.mat");

%Ringed Distribution
data_Ringed_U=load("Ringed_EM_U.mat");
data_Ringed_V=load("Ringed_EM_V.mat");


%Random Distributioin
data_Rand_U=load("Rand_EM_U.mat");
data_Rand_V=load("Rand_EM_V.mat");

MLhpU = 10 * log10(10.^((data_Rand_U.ML_series)/10) / 2);
MLhpV = 10 * log10(10.^((data_Rand_V.ML_series)/10) / 2);
load ColorLayouts.mat
%%
%UHF Average Side Lobe Comparison
figure('Name', 'Mean Side Lobe UHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_U.ML_series,'-*r', 'LineWidth', 2,'MarkerIndices',1:3:length(MLhpU))
hold on
plot(1:length(data_Rand_U.ML_series),MLhpU,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_U.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Uni_U.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Linear_U.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_U.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_U.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Ringed_U.SL_series, 'LineWidth', 2)
grid
ylim([-3 27])
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
% title('Electronic & Mechanical Steering UHF Distributions: Mean Side Lobe')
xlim([1 90])
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend('ML','ML_{HP}',...
    '\langleSL(\phi)\rangle: Random',...
    '\langleSL(\phi)\rangle: Uniform',...
    '\langleSL(\phi)\rangle: Linear',...
    '\langleSL(\phi)\rangle: Crosslinear',...
    '\langleSL(\phi)\rangle: Yshaped',...
    '\langleSL(\phi)\rangle: Ringed',...
    "FontSize", 10, "NumColumns", 2,"Location", "southwest")

%VHF Average Side Lobe Comparison
figure('Name', 'Mean Side Lobe VHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_V.ML_series,'-*r', 'LineWidth', 2,'MarkerIndices',1:3:length(MLhpU))
hold on
plot(1:length(data_Rand_U.ML_series),MLhpV,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Uni_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.SL_series, 'LineWidth', 2)
grid
ylim([-3 27])
% title('Electronic & Mechanical Steering VHF Distributions: Mean Side Lobe')
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xlim([1 90])
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend('ML','ML_{HP}','\langleSL(\phi)\rangle: Random','\langleSL(\phi)\rangle: Uniform','\langleSL(\phi)\rangle: Linear',...
    '\langleSL(\phi)\rangle: Crosslinear','\langleSL(\phi)\rangle: Yshaped',...
    '\langleSL(\phi)\rangle: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "southwest")
%%
% UHF Max Side Lobe Comparison
figure('Name', 'Max Side Lobe UHF');

% ML (highlighted red with markers)
plot(1:length(data_Rand_U.ML_series), data_Rand_U.ML_series, '-*r', ...
    'LineWidth', 2, 'MarkerIndices', 1:3:length(MLhpU))
hold on

% ML_HP (highlighted dashed red)
plot(1:length(data_Rand_U.ML_series), MLhpU, '-.r', 'LineWidth', 2)

% SLmax: Random (highlighted blue)
plot(1:length(data_Rand_U.ML_series), data_Rand_U.SLmax, 'LineWidth', 2)

% SLmax: Uniform (faded blue)
plot(1:length(data_Rand_U.ML_series), data_Uni_U.SLmax, 'LineWidth',2)

% SLmax: Linear (faded red)
plot(1:length(data_Rand_U.ML_series), data_Linear_U.SLmax, 'LineWidth', 2)

% SLmax: Crosslinear (faded gray)
plot(1:length(data_Rand_U.ML_series), data_CrossLinear_U.SLmax, 'LineWidth', 2)

% SLmax: Yshaped (faded yellow-green)
plot(1:length(data_Rand_U.ML_series), data_Yshaped_U.SLmax, 'LineWidth', 2)

% SLmax: Ringed (highlighted purple)
plot(1:length(data_Rand_U.ML_series), data_Ringed_U.SLmax, 'LineWidth', 2)

% Final plot formatting
grid on
ylim([3 27])
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xlim([1 90])
% title('Electronic and Mechanical Steering UHF Distributions: Maximum Side Lobe')
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend('ML','ML_{HP}', ...
    'SL_{max}: Random','SL_{max}: Uniform','SL_{max}: Linear', ...
    'SL_{max}: Crosslinear','SL_{max}: Yshaped','SL_{max}: Ringed', ...
    "FontSize", 10, "NumColumns", 2, "Location", "southwest")


%VHF Max Side Lobe Comparisonr
figure('Name', 'Max Side Lobe VHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_V.ML_series,'-*r', 'LineWidth', 2,'MarkerIndices',1:3:length(MLhpU))
hold on
plot(1:length(data_Rand_U.ML_series),MLhpV,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.SLmax, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Uni_V.SLmax, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.SLmax, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.SLmax, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.SLmax, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.SLmax, 'LineWidth', 2)
grid
ylim([3 27])
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xlim([1 90])
% title('Electronic and Mechanical Steering VHF Distributions: Maximum Side Lobe')
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend('ML','ML_{HP}','SL_{max}: Random','SL_{max}: Uniform','SL_{max}: Linear',...
    'SL_{max}: Crosslinear','SL_{max}: Yshaped',...
    'SL_{max}: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "southwest")
%%
%UHF Average BP comparison
figure('Name', 'Mean Beam Pattern UHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_U.ML_series,'-*r', 'LineWidth', 2,'MarkerIndices',1:3:length(MLhpU))
hold on
plot(1:length(data_Rand_U.ML_series),MLhpU,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_U.MLC_avg_dB, 'LineWidth', 2,'Color',RandColor);
plot(1:length(data_Rand_U.ML_series),data_Uni_U.MLC_avg_dB, 'LineWidth', 2,'Color',UniColor);
plot(1:length(data_Rand_U.ML_series),data_Linear_U.MLC_avg_dB, 'LineWidth', 2,'Color',LinColor);
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_U.MLC_avg_dB, 'LineWidth', 2,'Color',ClinColor);
plot(1:length(data_Rand_U.ML_series),data_Yshaped_U.MLC_avg_dB, 'LineWidth', 2,'Color',YsColor);
plot(1:length(data_Rand_U.ML_series),data_Ringed_U.MLC_avg_dB, 'LineWidth', 2,'Color',RingedColor);
grid
ylim([16 29])
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
% title('Electronic Steering UHF Distributions: Mean Beam Pattern')
ylabel('Amplitude [dBi]', 'FontSize', 15)
xlim([1 90])
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend({'ML', 'ML_{HP}', ...
    'MLC ratio: Random','MLC ratio: Uniform',...
    'MLC ratio: Linear',...
    'MLC ratio: Crosslinear','MLC ratio: Yshaped',...
    'MLC ratio: Ringed'}, "FontSize", 10, "NumColumns", 2,"Location", "northeast")


%VHF Average BP comparison
figure('Name', 'Mean Beam Pattern VHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_V.ML_series,'-*r', 'LineWidth', 2,'MarkerIndices',1:3:length(MLhpU))
hold on
plot(1:length(data_Rand_U.ML_series),MLhpV,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.MLC_avg_dB, 'LineWidth', 2,'Color',RandColor)
plot(1:length(data_Rand_U.ML_series),data_Uni_V.MLC_avg_dB, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.MLC_avg_dB, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.MLC_avg_dB, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.MLC_avg_dB, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.MLC_avg_dB, 'LineWidth', 2,'Color',RingedColor)
grid
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xlim([1 90])
ylim([16 29])
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML', 'ML_{HP}', ...
    'MLC ratio: Random','MLC ratio: Uniform',...
    'MLC ratio: Linear',...
    'MLC ratio: Crosslinear','MLC ratio: Yshaped',...
    'MLC ratio: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "northeast")
hold off
%%

%UHF Half-power Beamwidth Comparison
figure('Name', 'Half-Power Beamwidth UHF');
% subplot(2,1,1)
% plot(1:length(data_Rand_U.ML_series),data_Rand_U.ML_series,'-*r', 'LineWidth', 2,'MarkerIndices',1:3:length(MLhpU),'Visible', 'off')
% hold on
% plot(1:length(data_Rand_U.ML_series),MLhpU,'-.r', 'LineWidth', 2,'Visible', 'off')
plot(1:length(data_Rand_U.ML_series),data_Rand_U.Fmean, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_U.ML_series),data_Uni_U.Fmean, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_U.ML_series),data_Linear_U.Fmean, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_U.Fmean, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_U.Fmean, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_U.ML_series),data_Ringed_U.Fmean, 'LineWidth', 2,'Color',RingedColor)
grid
ylim([0 23])
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [\circ]', 'FontSize', 15)
xlim([1 90])
xticks([0 10 20 30 40 50 60 70 80 90])
% title('Electronic and Mechanical Steering UHF Distributions: Half-power Beamwidth')
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend('BW_{HP}: Random',...
    'BW_{HP}: Uniform',...
    'BW_{HP}: Linear',...
    'BW_{HP}: Crosslinear',...
    'BW_{HP}: Yshaped',...
    'BW_{HP}: Ringed', "FontSize", 10, "NumColumns", 2,'Location','northwest')

%VHF Half-power Beamwidth Comparison
figure('Name', 'Half-Power Beamwidth VHF');
% subplot(2,1,2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.Fmean, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_U.ML_series),data_Uni_V.Fmean, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.Fmean, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.Fmean, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.Fmean, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.Fmean, 'LineWidth', 2,'Color',RingedColor)
grid
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [\circ]', 'FontSize', 15)
% title('Electronic and Mechanical Steering VHF Distributions: Half-power Beamwidth')
ylim([0 23])
xlim([1 90])
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend('BW_{HP}: Random',...
    'BW_{HP}: Uniform',...
    'BW_{HP}: Linear',...
    'BW_{HP}: Crosslinear',...
    'BW_{HP}: Yshaped',...
    'BW_{HP}: Ringed', "FontSize", 10, "NumColumns", 2,'Location','northwest')
%%
%%UHF Omegahp Comparison
figure('Name', 'Omega UHF');
% subplot(2,1,1)
% Random
plot(1:length(data_Rand_U.ML_series), data_Rand_U.Omegahp, 'LineWidth', 2,'Color',RandColor)
hold on
% Uniform – faded
plot(1:length(data_Rand_U.ML_series), data_Uni_U.Omegahp, 'LineWidth',2,'Color',UniColor)

% Linear – faded
plot(1:length(data_Rand_U.ML_series), data_Linear_U.Omegahp, 'LineWidth',2,'Color',LinColor)

% Crosslinear – faded
plot(1:length(data_Rand_U.ML_series), data_CrossLinear_U.Omegahp, 'LineWidth',2,'Color',ClinColor)

% Yshaped – faded
plot(1:length(data_Rand_U.ML_series), data_Yshaped_U.Omegahp, 'LineWidth',2,'Color',YsColor)

% Ringed – highlight
plot(1:length(data_Rand_U.ML_series), data_Ringed_U.Omegahp, 'LineWidth', 2,'Color',RingedColor)


FullSphere=4*pi;
% Plot settings
grid on
ylim([0 0.15])
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [sre]')

% title(sprintf('UHF Data, Full Sphere = [4\\pi sre, %.2f sre]', FullSphere))
xlim([1 90])
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend('\Omega_{SL>HP} [sr]: Random',...
    '\Omega_{SL>HP} [sr]: Uniform',...
    '\Omega_{SL>HP} [sr]: Linear',...
    '\Omega_{SL>HP} [sr]: Crosslinear',...
    '\Omega_{SL>HP} [sr]: Yshaped',...
    '\Omega_{SL>HP} [sr]: Ringed', "FontSize", 10, "NumColumns", 2,'Location','northeast')

%VHF Omegahp Comparison
figure('Name', 'Omega VHF');
% subplot(2,1,2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.Omegahp, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_U.ML_series),data_Uni_V.Omegahp, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.Omegahp, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.Omegahp, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.Omegahp, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.Omegahp, 'LineWidth', 2,'Color',RingedColor)
grid
ylim([0 0.15])
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
% title(sprintf('VHF Data, Full Sphere = [4\\pi sre, %.2f sre]', FullSphere))
ylabel('Amplitude [sre]')
xlim([1 90])
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend('\Omega_{SL>HP} [sr]: Random',...
    '\Omega_{SL>HP} [sr]: Uniform',...
    '\Omega_{SL>HP} [sr]: Linear',...
    '\Omega_{SL>HP} [sr]: Crosslinear',...
    '\Omega_{SL>HP} [sr]: Yshaped',...
    '\Omega_{SL>HP} [sr]: Ringed', "FontSize", 10, "NumColumns", 2)


