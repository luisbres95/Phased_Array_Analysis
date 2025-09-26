% Main Lobe and SideLobe Iteration - UHF Y-Shaped Array Version
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'

% General Parameters
Az_Elec = 0;    % Electronic Azimuthal Steering
El_Elec = 90;   % Electronic Elevation Steering
Az_Mech = 0;    % Mechanical Azimuthal Steering
El_Mech = 90;   % Mechanical Elevation Steering
theta = linspace(-90, 90, 361);
phi = linspace(-180, 180, 361);
dAz = 1;
dEl = 0.5;
Az = -180:dAz:180;
El = -90:dEl:90;

% UHF Parameters
fcUHF = 435e6;
c = physconst('LightSpeed');
k_U = 2*pi*fcUHF/c;
load Ant_UHF.mat AntUHF

% Rotate antenna pattern
ax = rotz(Az_Mech)*roty(90-El_Mech);
NewAntUHF = rotpat(AntUHF, Az, El, ax);
NewAntUHF_l = 10.^(NewAntUHF/10);

% Array Configuration
d_sep = 3; % Element separation distance (meters)

% Iteration Parameters
N_values = [1, 4, 6, 8, 10, 12, 14, 16, 18, 20];

% Initialize results storage
ML_series = []; SL_series = []; sky_series = [];
SLmax_series = []; F_series = []; 
SLhp_series = []; Omehahp_series = [];

for trial = 1:length(N_values)
    N = N_values(trial);
    
    % Generate Y-array coordinates
    [x, y, z] = coordsYArray(N, d_sep);
    
    % Calculate array pattern
    AF = arrayFm(k_U, x, y, z, phi, theta, Az_Elec, El_Elec);
    patt = AF .* NewAntUHF_l;
    V = 10*log10(patt);
    
    % Special handling for 1-element case
    if N == 1
        El_ind_rot = find(El == El_Elec);
        ML = V(El_ind_rot, 90);
        SL = mean(min(V));
        SLmax = mean(min(V));
        F = 75;
        
        % Northern hemisphere beam pattern average
        north_idx = find(El >= 0 & El <= 90);
        V_north = V(north_idx, :);
        V_lin = 10.^(V_north/10);
        avg_power = mean(V_lin(:));
        sky = 10*log10(pi*avg_power/2);
        
        % SLHP calculations
        SLhp_data = SLHP(V, Az, Az_Elec, El, El_Elec, 0);
        SLhp = SLhp_data.SLhp_sum;
        Omegahp = SLhp_data.Omega_sidelobe;
    else
        % Extract metrics for N > 1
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
    
    fprintf('Completed analysis for %d-element Y-array\n', N);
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
grid on

xlabel('Number of Elements', 'FontSize', 15)
ylabel('Amplitude', 'FontSize', 15)
% title('UHF Y-Shaped Array Performance', 'FontSize', 16)
legend({'ML [dBi]', '\langleSL(\phi)\rangle [dBi]', '\langleBP(\theta,\phi)\rangle [dBi]',...
    'SL_{max} [dBi]', 'BW_{HP} [\circ]', 'N_{SL>HP} [peaks]', '\Omega_{SL>HP} [sr]'},...
    "Location", "northeast", "FontSize", 10, "NumColumns", 2);

xticks(1:length(N_values))
xticklabels({'1','4','6','8','10','12','14','16','18','20'})
hold off

save('Data_Yshaped_U.mat',"ML_series","SL_series","sky_series","SLmax_series","F_series","SLhp_series",...
     "Omehahp_series")