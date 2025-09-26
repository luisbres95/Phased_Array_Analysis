clear; clear all; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'

% General Parameters
minDist = 3;
Az_Elec = 0;
El_Elec = 90;
Az_Mech = 0;
El_Mech = 90;
theta = linspace(-90, 90, 361);
phi = linspace(-180, 180, 361);
dAz = 1;
dEl = 0.5;
Az = -180:dAz:180;
El = -90:dEl:90;
fcUHF = 435e6;
c = physconst('LightSpeed');
k_U = 2 * pi * fcUHF / c;
load Ant_UHF.mat AntUHF

ax = rotz(Az_Mech) * roty(90 - El_Mech);
NewAntUHF = rotpat(AntUHF, Az, El, ax);
NewAntUHF_l = 10.^(NewAntUHF / 10);

% Iteration Parameters
N_values = [1, 4, 6, 8, 10, 12, 14, 16, 18, 20];
r_values = [3, 3, 5, 6.5, 6.5, 6.5, 7.5, 7.5, 7.8, 10];

ML_series = [];
SL_series = [];
sky_series = [];
SLmax_series = [];
F_series = [];
SLhp_series = [];
Omehahp_series = [];

V_all = cell(1, length(N_values)); % Cell array to store beam patterns

for trial = 1:length(N_values)
    N = N_values(trial);
    r = r_values(trial);
    attempts = 0;
    success = false;

    while ~success && attempts < 10
        try
            [x, y] = GPR(N, r, minDist);
            z = zeros(1, length(x));
            success = true;
        catch
            r = r + 0.5; % Increase radius to fit antennas
            minDist = minDist * 0.95; % Slightly relax minimum distance
            attempts = attempts + 1;
        end
    end

    if ~success
        fprintf('Trial %d: Failed to place %d elements even after adjustments. Skipping.\n', trial, N);
        continue;
    end

    AF = arrayFm(k_U, x, y, z, phi, theta, Az_Elec, El_Elec);
    patt = AF .* NewAntUHF_l;
    V = 10 * log10(patt);

    V_all{trial} = V; % Store for GIF animation

    MLS_data = MSL_extractor(V, Az_Elec, El_Elec, Az, El, y);
    SLhp_data = SLhalfpower(V, Az, Az_Elec, El, El_Elec, y);

    ML = mean(MLS_data.MainLobe);
    
    SL = 10*log10(mean(10.^(MLS_data.SideLobe/10)));
    SLmax = max(MLS_data.SideLobe);
    F = mean(MLS_data.FWHM);
    SLhp = SLhp_data.SLhp_sum;
    sky = SLhp_data.MLC_avg_dB;
    Omegahp = SLhp_data.Omega_sidelobe;

    ML_series = [ML_series, ML];
    SL_series = [SL_series, SL];
    sky_series = [sky_series, sky];
    SLmax_series = [SLmax_series, SLmax];
    F_series = [F_series, F];
    SLhp_series = [SLhp_series, SLhp];
    Omehahp_series = [Omehahp_series, Omegahp];

    fprintf('Trial %d:\nNumber of elements: %d\nSeparation distance: %.2f\nArray baseline Radius: %.2f\n', trial, N, minDist, r);
end

% Array Configurations
% 1 Element Array
x1 = 0;
y1 = 0;
z1 = 0;
AF1 = arrayFm(k_U, x1, y1, z1, phi, theta, Az_Elec, El_Elec);
patt1 = AF1 .* NewAntUHF_l;
V1 = 10 * log10(patt1);
El_ind_rot = find(El == El_Elec);
El_Elec1 = 10;
[F1, Fvec] = FWHM_calc(V1, El_ind_rot, El_Elec1, Az, El);

SLhp_V1 = SLHP(V1, Az, Az_Elec, El, El_Elec, y1);
SLhp1 = SLhp_V1.SLhp_sum;
Omegahp1 = SLhp_V1.Omega_sidelobe;

SLhp_series(1) = SLhp1;
Omehahp_series(1) = Omegahp1;
F_series(1) = F1;

% Plot results
figure(1)
plot(1:length(N_values), ML_series, 'r', 'LineWidth', 2)
hold on
plot(1:length(N_values), SL_series, 'b', 'LineWidth', 2)
plot(1:length(N_values), sky_series, 'm', 'LineWidth', 2)
plot(1:length(N_values), SLmax_series, 'LineWidth', 2)
plot(1:length(N_values), F_series, 'LineWidth', 2)
plot(1:length(N_values), SLhp_series, 'LineWidth', 2)
plot(1:length(N_values), Omehahp_series, 'LineWidth', 2)
grid
xlabel('Number of Elements of Array', 'FontSize', 15)
ylabel('Amplitude', 'FontSize', 15)
ylim([-5 F1+5])
legend({'ML [dBi]', '\langleSL(\phi)\rangle [dBi]', 'MLC ratio [dBi]',...
    'SL_{max} [dBi]', 'BW_{HP} [\circ]', 'N_{SL>HP} [peaks]', '\Omega_{SL>HP} [sr]'},...
    "Location", "northeast", "FontSize", 10, "NumColumns", 2);
xticks(1:length(N_values));
xticklabels(arrayfun(@num2str, N_values, 'UniformOutput', false));
hold off

 save('Data_Rand_U.mat',"ML_series","SL_series","sky_series","SLmax_series","F_series","SLhp_series",...
     "Omehahp_series")
%%
% filename = 'IterElemSweep.gif';
figure(3);

for trial = 1:length(N_values)
    if isempty(V_all{trial})
        continue; % Skip empty trials
    end

    clf;
    V_trial = V_all{trial};
    CBPslicePlotter(V_trial, Az, El, dEl, 0, 'b'); 
    title(sprintf('Number of elements = %d', N_values(trial)));
    drawnow;

    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    % % Ensuring consistent delay for all frames
    % if trial == 1
    %     imwrite(imind, cm, filename, 'gif', 'LoopCount', inf, 'DelayTime', 1);
    % else
    %     imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 1);
    % end
end

