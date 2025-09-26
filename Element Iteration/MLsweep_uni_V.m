% Main Lobe and SideLobe Iteration - VHF Uniform Array Version
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'

% General Parameters
minDist = 4.42;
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

fcVHF = 145e6;
c = physconst('LightSpeed');
k_V = 2 * pi * fcVHF / c;

load Ant_VHF.mat AntVHF
ax = rotz(Az_Mech) * roty(90 - El_Mech);
NewAntVHF = rotpat(AntVHF, Az, El, ax);
NewAntVHF_l = 10.^(NewAntVHF / 10);

% Iteration Parameters
N_values = [1, 4, 6, 8, 10, 12, 14, 16, 18, 20];
r_values = [0, 3, 3, 3, 3, 3, 3, 3, 3, 3]; % Radius values for uniform arrays

ML_series = [];
SL_series = [];
sky_series = [];
SLmax_series = [];
F_series = [];
SLhp_series = [];
Omehahp_series = [];

for trial = 1:length(N_values)
    N = N_values(trial);
    r = r_values(trial);
    
    % Generate uniform array coordinates
    if N == 1
        x = 0; y = 0; z = 0;
    else
        [x, y, z] = uniform_array_coordinates(N, r);
    end
    
    % Calculate array pattern
    AF = arrayFm(k_V, x, y, z, phi, theta, Az_Elec, El_Elec);
    patt = AF .* NewAntVHF_l;
    V = 10 * log10(patt);
    
    % Special handling for 1-element case
    if N == 1
        
        El_ind_rot = find(El == El_Elec);
        ML = V(El_ind_rot, 90);
        SL = mean(min(V));
        SLmax = mean(min(V));
        F = 75;
        northern_hemisphere_indices = find(El >= 0 & El <= 90); % Extract indices where El is between 0 and 90 degrees

        Vbp_northern = V(northern_hemisphere_indices, :); % Extract corresponding Vuhf values
        Vbp_N_lin=10.^(Vbp_northern/10);
        El_rad=deg2rad(El(northern_hemisphere_indices));
        
        % cos_weight=cos(El_rad);
        cos_weight=1;
        % Apply cosine weighting across the rows (elevation)
        weighted_Vbp = Vbp_N_lin .* cos_weight(:);
        % Calculate the average over the whole array
        average_Vbp = mean(weighted_Vbp(:));  % Final average
        sky=10*log10(pi*average_Vbp/2); %UHF sky gain average [dBi] for 0 to 90 degrees elevation
        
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

    fprintf('Trial %d:\nNumber of elements: %d\nArray baseline Radius: %.2f\n', trial, N, r);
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

save('Data_Uni_V.mat',"ML_series","SL_series","sky_series","SLmax_series","F_series","SLhp_series",...
    "Omehahp_series")


