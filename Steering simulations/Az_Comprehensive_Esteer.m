clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'

dAz = 1;
dEl = 0.5;
Az = -180:dAz:180;
El = -90:dEl:90;
data_Uni_U=load("Az_EsData_uni_U.mat");

data_Rand_U=load("Az_EsData_Rand_U.mat");

data_lin_U=load("Az_EsData_lin_U.mat");

data_ringed_U=load("Az_EsData_ringed_U.mat");

data_Ys_U=load("Az_EsData_Yshaped_U.mat");

data_clin_U=load("Az_EsData_clin_U.mat");

data_Uni_V=load("Az_EsData_uni_V.mat");

data_Rand_V=load("Az_EsData_Rand_V.mat");

data_lin_V=load("Az_EsData_lin_V.mat");

data_ringed_V=load("Az_EsData_ringed_V.mat");

data_Ys_V=load("Az_EsData_Yshaped_V.mat");

data_clin_V=load("Az_EsData_clin_V.mat");

load ColorLayouts.mat

% "RandColor","UniColor","LinColor","ClinColor","YsColor","RingedColor"
Lw=0.5;
figure('Name', 'AzSweep SLmax UHF');
% subplot(2,1,1)
plot(Az, 2*(90 - data_Rand_U.SLmax_deg_all), 'LineWidth', 4*Lw, 'Color', RandColor)
hold on
plot(Az, 2*(90 - data_Uni_U.SLmax_deg_all), 'LineWidth', Lw, 'Color', UniColor)
plot(Az, 2*(90 - data_lin_U.SLmax_deg_all), 'LineWidth', Lw, 'Color', LinColor)
plot(Az, 2*(90 - data_clin_U.SLmax_deg_all), 'LineWidth', Lw, 'Color', ClinColor)
plot(Az, 2*(90 - data_Ys_U.SLmax_deg_all), 'LineWidth', Lw, 'Color', YsColor)
plot(Az, 2*(90 - data_ringed_U.SLmax_deg_all), 'LineWidth', 4*Lw, 'Color', RingedColor)
legend('\Delta\theta: Random',...
    '\Delta\theta: Uniform',...
    '\Delta\theta: Linear',...
    '\Delta\theta: Crosslinear',...
    '\Delta\theta: Yshaped',...
    '\Delta\theta: Ringed',...
    "FontSize", 12, "NumColumns", 2,"Location", "northwest")
grid
xlim([min(Az) max(Az)])
ylim([25 140])
% title('UHF: Maximum Side Lobe Intersection Angles')
xlabel('Azimuth angle [\circ]')
ylabel('\Delta\theta [\circ]')
hold off


figure('Name', 'AzSweep SLmax VHF');
% subplot(2,1,2)
plot(Az, 2*(90 - data_Rand_V.SLmax_deg_all), 'LineWidth', 4*Lw, 'Color', RandColor)
hold on
plot(Az, 2*(90 - data_Uni_V.SLmax_deg_all), 'LineWidth', Lw, 'Color', UniColor)
plot(Az, 2*(90 - data_lin_V.SLmax_deg_all), 'LineWidth', Lw, 'Color', LinColor)
plot(Az, 2*(90 - data_clin_V.SLmax_deg_all), 'LineWidth', Lw, 'Color', ClinColor)
plot(Az, 2*(90 - data_Ys_V.SLmax_deg_all), 'LineWidth', Lw, 'Color', YsColor)
plot(Az, 2*(90 - data_ringed_V.SLmax_deg_all), 'LineWidth', 4*Lw, 'Color', RingedColor)
legend('\Delta\theta: Random',...
    '\Delta\theta: Uniform',...
    '\Delta\theta: Linear',...
    '\Delta\theta: Crosslinear',...
    '\Delta\theta: Yshaped',...
    '\Delta\theta: Ringed',...
    "FontSize", 12, "NumColumns", 2,"Location", "southwest")
grid
xlim([min(Az) max(Az)])
ylim([25 140])
% title('VHF: Maximum Side Lobe Intersection Angles')
xlabel('Azimuth angle [\circ]')
ylabel('\Delta\theta [\circ]')
hold off


figure('Name', 'AzSweep SLmean UHF');
% subplot(2,1,1)
plot(Az, 2*(90 - data_Rand_U.SLmean_deg_all), 'LineWidth', 4*Lw, 'Color', RandColor)
hold on
plot(Az, 2*(90 - data_Uni_U.SLmean_deg_all), 'LineWidth', Lw, 'Color', UniColor)
plot(Az, 2*(90 - data_lin_U.SLmean_deg_all), 'LineWidth', Lw, 'Color', LinColor)
plot(Az, 2*(90 - data_clin_U.SLmean_deg_all), 'LineWidth', Lw, 'Color', ClinColor)
plot(Az, 2*(90 - data_Ys_U.SLmean_deg_all), 'LineWidth', Lw, 'Color', YsColor)
plot(Az, 2*(90 - data_ringed_U.SLmean_deg_all), 'LineWidth', 4*Lw, 'Color', RingedColor)

legend('\Delta\theta: Random',...
    '\Delta\theta: Uniform',...
    '\Delta\theta: Linear',...
    '\Delta\theta: Crosslinear',...
    '\Delta\theta: Yshaped',...
    '\Delta\theta: Ringed',...
    "FontSize", 12, "NumColumns", 2,"Location", "northwest")
grid
xlim([min(Az) max(Az)])
ylim([50 163])
% title('UHF: Mean Side Lobe Intersection Angles')
xlabel('Azimuth angle [\circ]')
ylabel('\Delta\theta [\circ]')
hold off

%%%%



figure('Name', 'AzSweep SLmax VHF');
% subplot(2,1,2)
plot(Az, 2*(90 - data_Rand_V.SLmean_deg_all), 'LineWidth', 4*Lw, 'Color', RandColor)
hold on
plot(Az, 2*(90 - data_Uni_V.SLmean_deg_all), 'LineWidth', Lw, 'Color', UniColor)
plot(Az, 2*(90 - data_lin_V.SLmean_deg_all), 'LineWidth', Lw, 'Color', LinColor)
plot(Az, 2*(90 - data_clin_V.SLmean_deg_all), 'LineWidth', Lw, 'Color', ClinColor)
plot(Az, 2*(90 - data_Ys_V.SLmean_deg_all), 'LineWidth', Lw, 'Color', YsColor)
plot(Az, 2*(90 - data_ringed_V.SLmean_deg_all), 'LineWidth', 4*Lw, 'Color', RingedColor)
legend('\Delta\theta: Random',...
    '\Delta\theta: Uniform',...
    '\Delta\theta: Linear',...
    '\Delta\theta: Crosslinear',...
    '\Delta\theta: Yshaped',...
    '\Delta\theta: Ringed',...
    "FontSize", 12, "NumColumns", 2,"Location", "southwest")
grid
xlim([min(Az) max(Az)])
ylim([50 163])
% title('VHF: Mean Side Lobe Intersection Angles')
xlabel('Azimuth angle [\circ]')
ylabel('\Delta\theta [\circ]')
hold off

%%

figure(5)
subplot(2,1,1)
plot(Az, 2*(90 - data_Rand_U.SLmean_deg_all), 'LineWidth', 4*Lw)
hold on
plot(Az, 2*(90 - data_Rand_U.SLmax_deg_all), 'LineWidth', 4*Lw)
legend('ML\cap\langleSL(\phi)\rangle',...
    'ML\capSL_{max}',...
    "FontSize", 10,"Location", "southwest")
xlabel('Azimuth angle [\circ]')
ylabel('\Delta\theta [\circ] for UHF')
xlim([min(Az) max(Az)])
ylim([40 85])
grid
hold off

subplot(2,1,2)
plot(Az, 2*(90 - data_Rand_V.SLmean_deg_all), 'LineWidth', 4*Lw)
hold on
plot(Az, 2*(90 - data_Rand_V.SLmax_deg_all), 'LineWidth', 4*Lw)
legend('ML\cap\langleSL(\phi)\rangle',...
    'ML\capSL_{max}',...
    "FontSize", 10,"Location", "southwest")
xlabel('Azimuth angle [\circ]')
ylabel('\Delta\theta [\circ] for VHF')
xlim([min(Az) max(Az)])
ylim([55 140])
grid
hold off