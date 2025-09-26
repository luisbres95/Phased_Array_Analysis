clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'



%Uniform Distribution
data_Uni=load("Uni_ABRA.mat");


%Linear Distribution
data_Linear=load("Lin_ABRA.mat");

%Cross-Linear Distribution
data_CrossLinear=load("CrossLin_ABRA.mat");


%Y-shaped Distribution
data_Yshaped=load("Yshaped_ABRA.mat");


%Ringed Distribution
data_Ringed=load("Ringed_ABRA.mat");



%Random Distributioin
data_Rand=load("Rand_ABRA.mat");

MLhpU = 10 * log10(10.^((data_Rand.ML_series_U)/10) / 2);
% X-band frequency setup
fcX=8.4145e9; %X-band frequency
c = physconst('LightSpeed'); % speed of light
k_X=2*pi*fcX/c; % X-band wave number
lbX=c/fcX;
r=linspace(5*lbX,10*5*lbX,10);
load ColorLayouts.mat

%%
% UHF Average Side Lobe Comparison
figure('Name', 'Mean Side Lobe UHF');

% ML: Red with markers
plot(r, data_Rand.ML_series_U, '-*r', 'LineWidth', 2)
hold on

% ML_HP: Dashed red
plot(r, MLhpU, '-.r', 'LineWidth', 2)

% Random: Blue
plot(r, data_Rand.SL_series_U, 'LineWidth', 2)

% Uniform: Faded blue
plot(r, data_Uni.SL_series_U, 'LineWidth', 2)

% Linear: Faded red
plot(r, data_Linear.SL_series_U, 'LineWidth', 2)

% Crosslinear: Faded gray
plot(r, data_CrossLinear.SL_series_U,  'LineWidth', 2)

% Yshaped: Faded yellow-green
plot(r, data_Yshaped.SL_series_U,  'LineWidth', 2)

% Ringed: Bold purple
plot(r, data_Ringed.SL_series_U, 'LineWidth', 2)

% Formatting
grid on
% title('Array Baseline Radius Analysis UHF Distributions: Mean Side Lobe')
ylim([4 24])

% Get current xticks
xticks_vals = get(gca, 'XTick');

% Create tick labels in terms of λ
xtick_labels = arrayfun(@(x) sprintf('%.0f$\\lambda$', x/lbX), xticks_vals, 'UniformOutput', false);

% Apply tick labels
xticklabels(xtick_labels);

% Tell MATLAB to interpret as LaTeX
set(gca, 'TickLabelInterpreter', 'latex');

xlim([min(r) max(r)])
ylabel('Amplitude [dBi]', 'FontSize', 15)
xlabel('Min Distance & Radius Increment [m]', 'FontSize', 15)
legend('ML','ML_{HP}',...
    '\langleSL(\phi)\rangle: Random',...
    '\langleSL(\phi)\rangle: Uniform',...
    '\langleSL(\phi)\rangle: Linear',...
    '\langleSL(\phi)\rangle: Crosslinear',...
    '\langleSL(\phi)\rangle: Yshaped',...
    '\langleSL(\phi)\rangle: Ringed',...
    "FontSize", 10, "NumColumns", 2, "Location", "southeast")



%%
% UHF Max Side Lobe Comparison
figure('Name', 'Max Side Lobe UHF');

% ML: Red with markers
plot(r, data_Rand.ML_series_U, '-*r', 'LineWidth', 2)
hold on

% ML_HP: Dashed red
plot(r, MLhpU, '-.r', 'LineWidth', 2)

% Random: Blue
plot(r, data_Rand.SLmax_U,'LineWidth', 2)

% Uniform: Faded blue
plot(r, data_Uni.SLmax_U, 'LineWidth', 2)

% Linear: Faded red
plot(r, data_Linear.SLmax_U, 'LineWidth', 2)

% Crosslinear: Faded gray
plot(r, data_CrossLinear.SLmax_U, 'LineWidth', 2)

% Yshaped: Faded yellow-green
plot(r, data_Yshaped.SLmax_U, 'LineWidth', 2)

% Ringed: Bold purple
plot(r, data_Ringed.SLmax_U, 'LineWidth', 2)

% Formatting
grid on
% title('Array Baseline Radius Analysis UHF Distributions: Maximum Side Lobe')
ylim([8 24])
xlim([min(r) max(r)])
% Get current xticks
xticks_vals = get(gca, 'XTick');

% Create tick labels in terms of λ
xtick_labels = arrayfun(@(x) sprintf('%.0f$\\lambda$', x/lbX), xticks_vals, 'UniformOutput', false);

% Apply tick labels
xticklabels(xtick_labels);

% Tell MATLAB to interpret as LaTeX
set(gca, 'TickLabelInterpreter', 'latex');

ylabel('Amplitude [dBi]', 'FontSize', 15)
xlabel('Min Distance & Radius Increment [m]', 'FontSize', 15)
legend('ML','ML_{HP}','SL_{max}: Random','SL_{max}: Uniform','SL_{max}: Linear',...
    'SL_{max}: Crosslinear','SL_{max}: Yshaped',...
    'SL_{max}: Ringed', "FontSize", 10, "NumColumns", 2, "Location", "southeast")



%%
%UHF Average BP comparison
figure('Name', 'Mean Beam Pattern UHF');
plot(r,data_Rand.ML_series_U,'-*r', 'LineWidth', 2)
hold on
plot(r,MLhpU,'-.r', 'LineWidth', 2)
plot(r,data_Rand.MLC_U, 'LineWidth', 2)
plot(r,data_Uni.MLC_U, 'LineWidth', 2)
plot(r,data_Linear.MLC_U, 'LineWidth', 2)
plot(r,data_CrossLinear.MLC_U, 'LineWidth', 2)
plot(r,data_Yshaped.MLC_U, 'LineWidth', 2)
plot(r,data_Ringed.MLC_U, 'LineWidth', 2)
grid
ylim([3 32])
xlim([min(r) max(r)])
ylabel('Amplitude [dBi]', 'FontSize', 15)
xlabel('Min Distance & Radius Increment [m]', 'FontSize', 15)
legend('ML','ML_{HP}','MLC ratio: Random','MLC ratio: Uniform',...
    'MLC ratio: Linear',...
    'MLC ratio: Crosslinear','MLC ratio: Yshaped',...
    'MLC ratio: Ringed', "FontSize", 10, "NumColumns", 2,"Location", "northeast")


%%
%UHF Half-power Beamwidth Comparison
figure('Name', 'Half-Power Beamwidth UHF');
% subplot(2,1,1)
% plot(r,data_Rand.ML_series_U,'-*r', 'LineWidth', 2,'Visible','off')
% hold on
% plot(r,MLhpU,'-.r', 'LineWidth', 2,'Visible','off')
plot(r,data_Rand.Fmean_U, 'LineWidth', 2,'Color',RandColor)
hold on
plot(r,data_Uni.Fmean_U, 'LineWidth', 2,'Color',UniColor)
plot(r,data_Linear.Fmean_U, 'LineWidth', 2,'Color',LinColor)
plot(r,data_CrossLinear.Fmean_U, 'LineWidth', 2,'Color',ClinColor)
plot(r,data_Yshaped.Fmean_U, 'LineWidth', 2,'Color',YsColor)
plot(r,data_Ringed.Fmean_U, 'LineWidth', 2,'Color',RingedColor)
grid
ylim([0.3 8])
xlim([min(r) max(r)])
ylabel('Amplitude [\circ]', 'FontSize', 15)
xlabel('Min Distance & Radius Increment [m]', 'FontSize', 15)
% title('Array Baseline Radius Analysis UHF Distributions: Half-power Beamwidth')
legend('BW_{HP}: Random',...
    'BW_{HP}: Uniform',...
    'BW_{HP}: Linear',...
    'BW_{HP}: Crosslinear',...
    'BW_{HP}: Yshaped',...
    'BW_{HP}: Ringed', "FontSize", 10, "NumColumns", 2,"Location","northeast")


%%
%%UHF Omegahp Comparison
figure('Name', 'Omega UHF');
% subplot(2,1,1)
% Random
plot(r, data_Rand.OmegahpU, 'LineWidth', 2,'Color',RandColor)
hold on
% Uniform – faded
plot(r, data_Uni.OmegahpU, 'LineWidth',2,'Color',UniColor)

% Linear – faded
plot(r, data_Linear.OmegahpU, 'LineWidth',2,'Color',LinColor)

% Crosslinear – faded
plot(r, data_CrossLinear.OmegahpU, 'LineWidth',2,'Color',ClinColor)

% Yshaped – faded
plot(r, data_Yshaped.OmegahpU, 'LineWidth',2,'Color',YsColor)

% Ringed – highlight
plot(r, data_Ringed.OmegahpU, 'LineWidth', 2,'Color',RingedColor)



% Plot settings
grid on
xlim([min(r) max(r)])
ylim([0 0.1])
xlabel('Min Distance & Radius Increment [m]', 'FontSize', 15)
ylabel('Amplitude [sre]', 'FontSize', 15)

legend('\Omega_{SL>HP}: Random',...
    '\Omega_{SL>HP}: Uniform',...
    '\Omega_{SL>HP}: Linear',...
    '\Omega_{SL>HP}: Crosslinear',...
    '\Omega_{SL>HP}: Yshaped',...
    '\Omega_{SL>HP}: Ringed', "FontSize", 10, "NumColumns", 2,'Location','northeast')


