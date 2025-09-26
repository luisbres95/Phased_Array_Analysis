% Main Lobe and SideLobe Iteration - Concentric Circle Random Array Version
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'

% General Parameters
minDist = 3;
Az_Elec = 0; % Electronic Azimuthal Steering
El_Elec = 90; % Electronic Elevation Steering
Az_Mech = 0; % Mechanical Azimuthal Steering
El_Mech = 90; % Mechanical Elevation Steering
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

% Array Configuration Parameters
MinDist1 = 3; % Minimum distance for inner circle
MinDist2 = 6; % Minimum distance for outer circle
type1 = 'random';
type2 = 'random';
delta = 1;

% Define concentric circle parameters for each array size
configs = struct(...
    'N4',  struct('Ni',2, 'Ri',4,  'No',2,  'Ro',10), ...
    'N6',  struct('Ni',3, 'Ri',6,  'No',3,  'Ro',11), ...
    'N8',  struct('Ni',4, 'Ri',9,  'No',4,  'Ro',12), ...
    'N10', struct('Ni',5, 'Ri',9,  'No',5,  'Ro',13), ...
    'N12', struct('Ni',6, 'Ri',9,  'No',6,  'Ro',14), ...
    'N14', struct('Ni',7, 'Ri',12, 'No',7,  'Ro',16), ...
    'N16', struct('Ni',8, 'Ri',12, 'No',8,  'Ro',16), ...
    'N18', struct('Ni',8, 'Ri',12, 'No',8,  'Ro',16), ...
    'N20', struct('Ni',10,'Ri',12, 'No',10, 'Ro',20));

% Iteration Parameters
N_values = [1, 4, 6, 8, 10, 12, 14, 16, 18, 20];

ML_series = [];
SL_series = [];
sky_series = [];
SLmax_series = [];
F_series = [];
SLhp_series = [];
Omehahp_series = [];

for trial = 1:length(N_values)
    N = N_values(trial);
    
    % Generate array coordinates
    if N == 1
        x = 0; y = 0; z = 0;
    elseif N>1
        cfg = configs.(['N' num2str(N)]);
        [x, y, z, ~] = TwoCirRandPoint(cfg.Ri, MinDist1, cfg.Ni, type1, ...
                                      cfg.Ro, MinDist2, cfg.No, type2, delta);
    end
    
    % Calculate array pattern
    AF = arrayFm(k_U, x, y, z, phi, theta, Az_Elec, El_Elec);
    patt = AF .* NewAntUHF_l;
    V = 10 * log10(patt);
    
    % Special handling for 1-element case
    if N == 1
        El_ind_rot = find(El == El_Elec);
        ML = V(El_ind_rot, 90);
        SL = mean(min(V));
        SLmax = mean(min(V));
        F = 75;
        
        % Calculate sky gain average for northern hemisphere (0-90° elevation)
        northern_hemisphere_indices = find(El >= 0 & El <= 90);
        Vbp_northern = V(northern_hemisphere_indices, :);
        Vbp_N_lin = 10.^(Vbp_northern/10);
        El_rad = deg2rad(El(northern_hemisphere_indices));
        cos_weight = 1; % No cosine weighting
        weighted_Vbp = Vbp_N_lin .* cos_weight(:);
        average_Vbp = mean(weighted_Vbp(:));
        sky = 10*log10(pi*average_Vbp/2);
        
        % SLHP calculations for 1-element
        SLhp_data = SLHP(V, Az, Az_Elec, El, El_Elec, 0);
        SLhp = SLhp_data.SLhp_sum;
        Omegahp = SLhp_data.Omega_sidelobe;
    else
        % Extract pattern metrics for arrays with N > 1
        MLS_data = MSL_extractor(V, Az_Elec, El_Elec, Az, El, y);
        SLhp_data = SLhalfpower(V, Az, Az_Elec, El, El_Elec, y);

        ML = mean(MLS_data.MainLobe);
        SL = 10*log10(mean(10.^(MLS_data.SideLobe/10)));
        SLmax = max(MLS_data.SideLobe);
        F = mean(MLS_data.FWHM);
        sky = SLhp_data.MLC_avg_dB;
        
        SLhp = SLhp_data.SLhp_sum;
        Omegahp = SLhp_data.Omega_sidelobe;
    end

    % Store results
    ML_series = [ML_series, ML];
    SL_series = [SL_series, SL];
    sky_series = [sky_series, sky];
    SLmax_series = [SLmax_series, SLmax];
    F_series = [F_series, F];
    SLhp_series = [SLhp_series, SLhp];
    Omehahp_series = [Omehahp_series, Omegahp];

    fprintf('Trial %d:\nNumber of elements: %d\n', trial, N);
    if N > 1
        fprintf('Inner circle: %d elements at R=%.1fm\nOuter circle: %d elements at R=%.1fm\n', ...
                cfg.Ni, cfg.Ri, cfg.No, cfg.Ro);
    end
end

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
ylim([-5 max(F_series)+5])
legend({'ML [dBi]', '\langleSL(\phi)\rangle [dBi]', '\langleBP(\theta,\phi)\rangle [dBi]',...
    'SL_{max} [dBi]', 'BW_{HP} [\circ]', 'N_{SL>HP} [peaks]', '\Omega_{SL>HP} [sr]'},...
    "Location", "northeast", "FontSize", 10, "NumColumns", 2);
xticks(1:length(N_values));
xticklabels(arrayfun(@num2str, N_values, 'UniformOutput', false));
hold off

save('Data_Ringed_U.mat',"ML_series","SL_series","sky_series","SLmax_series","F_series","SLhp_series",...
    "Omehahp_series")
