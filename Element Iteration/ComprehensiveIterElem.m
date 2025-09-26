clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'



%Uniform Distribution
data_Uni_U=load("Data_Uni_U.mat");
data_Uni_V=load("Data_Uni_V.mat");
% Now access variables as data_Y.ML_series, data_Y.SL_series, etc.
%Linear Distribution
data_Linear_U=load("Data_Linear_U.mat");
data_Linear_V=load("Data_Linear_V.mat");

%Cross-Linear Distribution
data_CrossLinear_U=load("Data_CrossLinear_U.mat");
data_CrossLinear_V=load("Data_CrossLinear_V.mat");

%Y-shaped Distribution
data_Yshaped_U=load("Data_Yshaped_U.mat");
data_Yshaped_V=load("Data_Yshaped_V.mat");

%Ringed Distribution
data_Ringed_U=load("Data_Ringed_U.mat");
data_Ringed_V=load("Data_Ringed_V.mat");


%Random Distributioin
data_Rand_U=load("Data_Rand_U.mat");
data_Rand_V=load("Data_Rand_V.mat");

MLhpU = 10 * log10(10.^((data_Rand_U.ML_series)/10) / 2);
MLhpV = 10 * log10(10.^((data_Rand_V.ML_series)/10) / 2);
load ColorLayouts.mat
%%
%UHF Average Side Lobe Comparison
RingedUSL=data_Ringed_U.SL_series;
RingedUSL(1)=data_Rand_U.SL_series(1);

LinearUSL=data_Linear_U.SL_series;
LinearUSL(1)=data_Rand_U.SL_series(1);

CrossLinearUSL=data_CrossLinear_U.SL_series;
CrossLinearUSL(1)=data_Rand_U.SL_series(1);

YshapedUSL=data_Yshaped_U.SL_series;
YshapedUSL(1)=data_Rand_U.SL_series(1);

figure('Name', 'Mean Side Lobe UHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_U.ML_series,'-*r', 'LineWidth', 2)
hold on
plot(1:length(data_Rand_U.ML_series),MLhpU,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_U.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Uni_U.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),LinearUSL, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),CrossLinearUSL, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),YshapedUSL, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),RingedUSL, 'LineWidth', 2)
grid
ylim([5 27])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_U.ML_series))
% title('Iteration Analysis UHF Distributions: Mean Side Lobe')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','\langleSL(\phi)\rangle: Random','\langleSL(\phi)\rangle: Uniform','\langleSL(\phi)\rangle: Linear',...
    '\langleSL(\phi)\rangle: Crosslinear','\langleSL(\phi)\rangle: Yshaped',...
    '\langleSL(\phi)\rangle: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "southeast")

%VHF Average Side Lobe Comparison
figure('Name', 'Mean Side Lobe VHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_V.ML_series,'-*r', 'LineWidth', 2)
hold on
plot(1:length(data_Rand_V.ML_series),MLhpV,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Uni_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.SL_series, 'LineWidth', 2)
grid
ylim([5 27])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_U.ML_series))
% title('Iteration Analysis VHF Distributions: Mean Side Lobe')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','\langleSL(\phi)\rangle: Random','\langleSL(\phi)\rangle: Uniform','\langleSL(\phi)\rangle: Linear',...
    '\langleSL(\phi)\rangle: Crosslinear','\langleSL(\phi)\rangle: Yshaped',...
    '\langleSL(\phi)\rangle: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "southeast")

%%
%UHF Max Side Lobe Comparison
RingedUSLmax=data_Ringed_U.SLmax_series;
RingedUSLmax(1)=data_Rand_U.SLmax_series(1);

LinearUSLmax=data_Linear_U.SLmax_series;
LinearUSLmax(1)=data_Rand_U.SLmax_series(1);

CrossLinearUSLmax=data_CrossLinear_U.SLmax_series;
CrossLinearUSLmax(1)=data_Rand_U.SLmax_series(1);

YshapedUSLmax=data_Yshaped_U.SLmax_series;
YshapedUSLmax(1)=data_Rand_U.SLmax_series(1);

figure('Name', 'Maximum Side Lobe UHF');

% ML: prominent red dashed
plot(1:length(data_Rand_U.ML_series), data_Rand_U.ML_series, '-*r', 'LineWidth', 2)
hold on

% ML_HP: red with markers
plot(1:length(data_Rand_U.ML_series), MLhpU, '-.r', 'LineWidth', 2)

% SLmax: Random - prominent blue
plot(1:length(data_Rand_U.ML_series), data_Rand_U.SLmax_series, 'LineWidth', 2)

% SLmax: Uniform - faded blue
plot(1:length(data_Rand_U.ML_series), data_Uni_U.SLmax_series, 'LineWidth', 2)

% SLmax: Linear - faded red
plot(1:length(data_Rand_U.ML_series), LinearUSLmax, 'LineWidth', 2)

% SLmax: Crosslinear - faded gray
plot(1:length(data_Rand_U.ML_series), CrossLinearUSLmax, 'LineWidth', 2)

% SLmax: Yshaped - faded yellow-green
plot(1:length(data_Rand_U.ML_series), YshapedUSLmax, 'LineWidth', 2)

% SLmax: Ringed - prominent purple
plot(1:length(data_Rand_U.ML_series), RingedUSLmax, 'LineWidth', 2)

% Formatting
grid on
ylim([5 27])
xlabel('Number of Elements', 'FontSize', 15)
% title('Iteration Analysis for UHF Distributions: Maximum Side Lobe ')
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_U.ML_series))
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','SL_{max}: Random','SL_{max}: Uniform','SL_{max}: Linear',...
    'SL_{max}: Crosslinear','SL_{max}: Yshaped','SL_{max}: Ringed', ...
    "FontSize", 10, "NumColumns", 2, "Location", "southeast")



%VHF Max Side Lobe Comparison
figure('Name', 'Maximum Side Lobe VHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_V.ML_series,'-*r', 'LineWidth', 2)
hold on
plot(1:length(data_Rand_V.ML_series),MLhpV,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.SLmax_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Uni_V.SLmax_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.SLmax_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.SLmax_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.SLmax_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.SLmax_series, 'LineWidth', 2)
grid
ylim([5 27])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_U.ML_series))
title('Iteration Analysis for VHF Distributions: Maximum Side Lobe ')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','SL_{max}: Random','SL_{max}: Uniform','SL_{max}: Linear',...
    'SL_{max}: Crosslinear','SL_{max}: Yshaped',...
    'SL_{max}: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "southeast")
%%
%UHF MLC ratio comparison
figure('Name', 'Meam Beam Pattern UHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_U.ML_series,'-*r', 'LineWidth', 2)
hold on
plot(1:length(data_Rand_U.ML_series),MLhpU,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_U.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Uni_U.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Linear_U.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_U.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_U.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Ringed_U.sky_series, 'LineWidth', 2)
grid
ylim([8 26])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_U.ML_series))
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','MLC ratio: Random','MLC ratio: Uniform',...
    'MLC ratio: Linear',...
    'MLC ratio: Crosslinear','MLC ratio: Yshaped',...
    'MLC ratio: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "southeast")

%VHF MLC ratio comparison
figure('Name', 'Meam Beam Pattern VHF');
plot(1:length(data_Rand_U.ML_series),data_Rand_V.ML_series,'-*r', 'LineWidth', 2)
hold on
plot(1:length(data_Rand_V.ML_series),MLhpV,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Uni_V.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.sky_series, 'LineWidth', 2)
grid
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_U.ML_series))
ylim([8 26])
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','MLC ratio: Random','MLC ratio: Uniform',...
    'MLC ratio: Linear',...
    'MLC ratio: Crosslinear','MLC ratio: Yshaped',...
    'MLC ratio: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "southeast")


%%
%UHF Half-power Beamwidth Comparison
RingedUF_series=data_Ringed_U.F_series;
RingedUF_series(1)=data_Rand_U.F_series(1);

LinearUF_series=data_Linear_U.F_series;
LinearUF_series(1)=data_Rand_U.F_series(1);

CrossLinearUF_series=data_CrossLinear_U.F_series;
CrossLinearUF_series(1)=data_Rand_U.F_series(1);

YshapedUF_series=data_Yshaped_U.F_series;
YshapedUF_series(1)=data_Rand_U.F_series(1);
figure('Name', 'Half-Power Beam-width UHF');
% subplot(2,1,1)
plot(1:length(data_Rand_U.ML_series),data_Rand_U.F_series, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_U.ML_series),data_Uni_U.F_series, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_U.ML_series),LinearUF_series, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_U.ML_series),CrossLinearUF_series, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_U.ML_series),YshapedUF_series, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_U.ML_series),RingedUF_series, 'LineWidth', 2,'Color',RingedColor)
grid
ylim([1 22])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [\circ]', 'FontSize', 15)
xticks(1:length(data_Rand_U.ML_series))
% title('Iteration Analysis for UHF Distributions: Half-Power Beam-width')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('BW_{HP}: Random',...
    'BW_{HP}: Uniform',...
    'BW_{HP}: Linear',...
    'BW_{HP}: Crosslinear',...
    'BW_{HP}: Yshaped',...
    'BW_{HP}: Ringed', "FontSize", 10, "NumColumns", 2)

%VHF Half-power Beamwidth Comparison
figure('Name', 'Half-Power Beam-width VHF');
% subplot(2,1,2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.F_series, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_U.ML_series),data_Uni_V.F_series, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.F_series, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.F_series, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.F_series, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.F_series, 'LineWidth', 2,'Color',RingedColor)
grid
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [\circ]', 'FontSize', 15)
ylim([1 22])
xticks(1:length(data_Rand_U.ML_series))
% title('Iteration Analysis for VHF Distributions: Half-Power Beam-width')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('BW_{HP} [\circ]: Random',...
    'BW_{HP} [\circ]: Uniform',...
    'BW_{HP} [\circ]: Linear',...
    'BW_{HP} [\circ]: Crosslinear',...
    'BW_{HP} [\circ]: Yshaped',...
    'BW_{HP} [\circ]: Ringed', "FontSize", 10, "NumColumns", 2)
%%


figure('Name', 'Omega UHF');
% subplot(2,1,1)
plot(1:length(data_Rand_U.ML_series),data_Rand_U.Omehahp_series, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_U.ML_series),data_Uni_U.Omehahp_series, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_U.ML_series),data_Linear_U.Omehahp_series, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_U.Omehahp_series, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_U.Omehahp_series, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_U.ML_series),data_Ringed_U.Omehahp_series, 'LineWidth', 2,'Color',RingedColor)
grid

xlabel('Number of Elements', 'FontSize', 15)
FullSphere=4*pi;
ylabel('Amplitude [sre]')
xticks(1:length(data_Rand_U.ML_series))
ylim([0 0.16])
% title(sprintf('UHF Data, Full Sphere = [4\\pi sre, %.2f sre]', FullSphere))
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('\Omega_{SL>HP}: Random',...
    '\Omega_{SL>HP}: Uniform',...
    '\Omega_{SL>HP}: Linear',...
    '\Omega_{SL>HP}: Crosslinear',...
    '\Omega_{SL>HP}: Yshaped',...
    '\Omega_{SL>HP}: Ringed', "FontSize", 10, "NumColumns", 2,'Location','northeast')

figure('Name', 'Omega VHF');
% subplot(2,1,2)
plot(1:length(data_Rand_U.ML_series),data_Rand_V.Omehahp_series, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_U.ML_series),data_Uni_V.Omehahp_series, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_U.ML_series),data_Linear_V.Omehahp_series, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_U.ML_series),data_CrossLinear_V.Omehahp_series, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_U.ML_series),data_Yshaped_V.Omehahp_series, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_U.ML_series),data_Ringed_V.Omehahp_series, 'LineWidth', 2,'Color',RingedColor)
grid
ylim([0 0.16])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [sre]')
xticks(1:length(data_Rand_U.ML_series))
% title(sprintf('VHF Data, Full Sphere = [4\\pi sre, %.2f sre]', FullSphere))
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('\Omega_{SL>HP}: Random',...
    '\Omega_{SL>HP}: Uniform',...
    '\Omega_{SL>HP}: Linear',...
    '\Omega_{SL>HP}: Crosslinear',...
    '\Omega_{SL>HP}: Yshaped',...
    '\Omega_{SL>HP}: Ringed', "FontSize", 10, "NumColumns", 2,'Location','northeast')
