clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'



%Uniform Distribution
data_Uni_X=load("Data_Uni_X.mat");

% Now access variables as data_Y.ML_series, data_Y.SL_series, etc.
%Linear Distribution
data_Linear_X=load("Data_Linear_X.mat");


%Cross-Linear Distribution
data_CrossLinear_X=load("Data_CrossLinear_X.mat");

%Y-shaped Distribution
data_Yshaped_X=load("Data_Yshaped_X.mat");


%Ringed Distribution
data_Ringed_X=load("Data_Ringed_X.mat");

%Random Distributioin
data_Rand_X=load("Data_Rand_X.mat");


MLhpU = 10 * log10(10.^((data_Rand_X.ML_series)/10) / 2);

load ColorLayouts.mat

%% X Average Side Lobe Comparison
RingedUSL=data_Ringed_X.SL_series;
RingedUSL(1)=data_Rand_X.SL_series(1);

LinearUSL=data_Linear_X.SL_series;
LinearUSL(1)=data_Rand_X.SL_series(1);

CrossLinearUSL=data_CrossLinear_X.SL_series;
CrossLinearUSL(1)=data_Rand_X.SL_series(1);

YshapedUSL=data_Yshaped_X.SL_series;
YshapedUSL(1)=data_Rand_X.SL_series(1);

figure('Name', 'Mean Side Lobe X');
plot(1:length(data_Rand_X.ML_series),data_Rand_X.ML_series,'-*r', 'LineWidth', 2)
hold on
plot(1:length(data_Rand_X.ML_series),MLhpU,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),data_Rand_X.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),data_Uni_X.SL_series, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),LinearUSL, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),CrossLinearUSL, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),YshapedUSL, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),RingedUSL, 'LineWidth', 2)
grid
ylim([-10 35])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_X.ML_series))
title('Element Sweep Analysis PatchX Layouts: Mean Side Lobe')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','\langleSL(\phi)\rangle: Random','\langleSL(\phi)\rangle: Uniform','\langleSL(\phi)\rangle: Linear',...
    '\langleSL(\phi)\rangle: Crosslinear','\langleSL(\phi)\rangle: Yshaped',...
    '\langleSL(\phi)\rangle: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "northwest")



%% X Max Side Lobe Comparison
RingedUSLmax=data_Ringed_X.SLmax_series;
RingedUSLmax(1)=data_Rand_X.SLmax_series(1);

LinearUSLmax=data_Linear_X.SLmax_series;
LinearUSLmax(1)=data_Rand_X.SLmax_series(1);

CrossLinearUSLmax=data_CrossLinear_X.SLmax_series;
CrossLinearUSLmax(1)=data_Rand_X.SLmax_series(1);

YshapedUSLmax=data_Yshaped_X.SLmax_series;
YshapedUSLmax(1)=data_Rand_X.SLmax_series(1);

figure('Name', 'Maximum Side Lobe X');

% ML: prominent red dashed
plot(1:length(data_Rand_X.ML_series), data_Rand_X.ML_series, '-*r', 'LineWidth', 2)
hold on

% ML_HP: red with markers
plot(1:length(data_Rand_X.ML_series), MLhpU, '-.r', 'LineWidth', 2)

% SLmax: Random - prominent blue
plot(1:length(data_Rand_X.ML_series), data_Rand_X.SLmax_series, 'LineWidth', 2)

% SLmax: Uniform - faded blue
plot(1:length(data_Rand_X.ML_series), data_Uni_X.SLmax_series, 'LineWidth', 2)

% SLmax: Linear - faded red
plot(1:length(data_Rand_X.ML_series), LinearUSLmax, 'LineWidth', 2)

% SLmax: Crosslinear - faded gray
plot(1:length(data_Rand_X.ML_series), CrossLinearUSLmax, 'LineWidth', 2)

% SLmax: Yshaped - faded yellow-green
plot(1:length(data_Rand_X.ML_series), YshapedUSLmax, 'LineWidth', 2)

% SLmax: Ringed - prominent purple
plot(1:length(data_Rand_X.ML_series), RingedUSLmax, 'LineWidth', 2)

% Formatting
grid on
ylim([-10 35])
xlabel('Number of Elements', 'FontSize', 15)
title('Element Sweep Analysis for PatchX Layouts: Maximum Side Lobe ')
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_X.ML_series))
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','SL_{max}: Random','SL_{max}: Uniform','SL_{max}: Linear',...
    'SL_{max}: Crosslinear','SL_{max}: Yshaped','SL_{max}: Ringed', ...
    "FontSize", 10, "NumColumns", 2, "Location", "northwest")





%% UHF MLC ratio comparison
figure('Name', 'Meam Beam Pattern X');
plot(1:length(data_Rand_X.ML_series),data_Rand_X.ML_series,'-*r', 'LineWidth', 2)
hold on
plot(1:length(data_Rand_X.ML_series),MLhpU,'-.r', 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),data_Rand_X.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),data_Uni_X.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),data_Linear_X.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),data_CrossLinear_X.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),data_Yshaped_X.sky_series, 'LineWidth', 2)
plot(1:length(data_Rand_X.ML_series),data_Ringed_X.sky_series, 'LineWidth', 2)
grid
ylim([2 30])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticks(1:length(data_Rand_X.ML_series))
title('Element Sweep Analysis for PatchX Layouts: MLC Ratio')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('ML','ML_{HP}','MLC ratio: Random','MLC ratio: Uniform',...
    'MLC ratio: Linear',...
    'MLC ratio: Crosslinear','MLC ratio: Yshaped',...
    'MLC ratio: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "northwest")




%% X Half-power Beamwidth Comparison
RingedUF_series=data_Ringed_X.F_series;
RingedUF_series(1)=data_Rand_X.F_series(1);

LinearUF_series=data_Linear_X.F_series;
LinearUF_series(1)=data_Rand_X.F_series(1);

CrossLinearUF_series=data_CrossLinear_X.F_series;
CrossLinearUF_series(1)=data_Rand_X.F_series(1);

YshapedUF_series=data_Yshaped_X.F_series;
YshapedUF_series(1)=data_Rand_X.F_series(1);
figure('Name', 'Half-Power Beam-width X');
% subplot(2,1,1)
plot(1:length(data_Rand_X.ML_series),data_Rand_X.F_series, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_X.ML_series),data_Uni_X.F_series, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_X.ML_series),LinearUF_series, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_X.ML_series),CrossLinearUF_series, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_X.ML_series),YshapedUF_series, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_X.ML_series),RingedUF_series, 'LineWidth', 2,'Color',RingedColor)
grid
ylim([0 35])
xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude [\circ]', 'FontSize', 15)
xticks(1:length(data_Rand_X.ML_series))
title('Element Sweep Analysis for PatchX Layouts: Half-Power Beam-width')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('BW_{HP}: Random',...
    'BW_{HP}: Uniform',...
    'BW_{HP}: Linear',...
    'BW_{HP}: Crosslinear',...
    'BW_{HP}: Yshaped',...
    'BW_{HP}: Ringed', "FontSize", 10, "NumColumns", 2)


%% Omega X comparison


figure('Name', 'Omega X');
plot(1:length(data_Rand_X.ML_series),data_Rand_X.Omehahp_series, 'LineWidth', 2,'Color',RandColor)
hold on
plot(1:length(data_Rand_X.ML_series),data_Uni_X.Omehahp_series, 'LineWidth', 2,'Color',UniColor)
plot(1:length(data_Rand_X.ML_series),data_Linear_X.Omehahp_series, 'LineWidth', 2,'Color',LinColor)
plot(1:length(data_Rand_X.ML_series),data_CrossLinear_X.Omehahp_series, 'LineWidth', 2,'Color',ClinColor)
plot(1:length(data_Rand_X.ML_series),data_Yshaped_X.Omehahp_series, 'LineWidth', 2,'Color',YsColor)
plot(1:length(data_Rand_X.ML_series),data_Ringed_X.Omehahp_series, 'LineWidth', 2,'Color',RingedColor)
grid

xlabel('Number of Elements', 'FontSize', 15)
FullSphere=4*pi;
ylabel('Amplitude [sre]')
xticks(1:length(data_Rand_X.ML_series))
ylim([0 0.07])
title('Element Sweep Analysis for PatchX Layouts: Omega')
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
legend('\Omega_{SL>HP}: Random',...
    '\Omega_{SL>HP}: Uniform',...
    '\Omega_{SL>HP}: Linear',...
    '\Omega_{SL>HP}: Crosslinear',...
    '\Omega_{SL>HP}: Yshaped',...
    '\Omega_{SL>HP}: Ringed', "FontSize", 10, "NumColumns", 2,'Location','northeast')

