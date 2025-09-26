%Main Lobe and SideLobe Iteration
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
%General Parameters
theta = linspace(-90, 90, 361); % Elevation angles from 0 to 180 degrees
phi = linspace(-180, 180, 361); % Azimuth angles from 0 to 360 degrees
dAz=1;
dEl=0.5;
Az=-180:dAz:180;
El=-90:dEl:90;
fcVHF=145e6;
c = physconst ('LightSpeed');
k_V=2*pi*fcVHF/c;

load Ant_VHF.mat AntVHF
% Array Element Coordinates
%Uniform Array
Coord_uni=[0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9;...
                0 0 0 0 3 3 3 3 6 6 6 6 9 9 9 9 12 12 12 12;...
                0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0];

x20 = Coord_uni(1,:);
y20 = Coord_uni(2,:);
z20 = Coord_uni(3,:);

% Mechanical Steering
Az_Mech = 0;
El_Mech = 90;
ax = rotz(Az_Mech) * roty(90 - El_Mech);
NewAntVHF = rotpat(AntVHF, Az, El, ax);
NewAntVHF_l = 10.^(NewAntVHF/10);

num_trials = length(Az);
num_elev = 91;

% Initialize storage
ML_all = zeros(num_trials, num_elev);
SLmean_all = zeros(num_trials, num_elev);
SLmax_all = zeros(num_trials, num_elev);

SLmean_deg_all = zeros(num_trials, 1);
SLmean_amp_all = zeros(num_trials, 1);
SLmax_deg_all = zeros(num_trials, 1);
SLmax_amp_all = zeros(num_trials, 1);

% Loop over Azimuth Steering Angles
for j = 1:num_trials
    Az_Elec = Az(j);

    El_Elec = zeros(1, num_elev);
    ML_series = zeros(1, num_elev);
    SLmean_series = zeros(1, num_elev);
    SLmax_series = zeros(1, num_elev);

    for i = 1:num_elev
        El_Elec(i) = num_elev - i;

        AF20 = arrayFm(k_V, x20, y20, z20, phi, theta, Az_Elec, El_Elec(i));
        pat20 = AF20 .* NewAntVHF_l;
        V20 = 10 * log10(pat20);

        MLS_data = MSL_extractor(V20, Az_Elec, El_Elec(i), Az, El, y20);

        ML_series(i) = MLS_data.MainLobe(j);
        SLmean_series(i)=10*log10(mean(10.^(MLS_data.SideLobe/10)));
        SLmax_series(i) = max(MLS_data.SideLobe);
        clc
        fprintf("Az %d/%d (%.0f°) | El %.0f° done\n", j, num_trials, Az(j), El_Elec(i));
        
    end

    ML_all(j, :) = ML_series;
    SLmean_all(j, :) = SLmean_series;
    SLmax_all(j, :) = SLmax_series;

    [SLmean_deg, SLmean_amp] = MLSLinter(ML_series, SLmean_series);
    SLmean_deg_all(j) = SLmean_deg;
    SLmean_amp_all(j) = SLmean_amp;

    [SLmax_deg, SLmax_amp] = MLSLinter(ML_series, SLmax_series);
    SLmax_deg_all(j) = SLmax_deg;
    SLmax_amp_all(j) = SLmax_amp;

    
end

% Save all
save('Az_EsData_uni_V.mat', ...
    "ML_all", "SLmean_all", "SLmax_all", ...
    "SLmean_deg_all", "SLmean_amp_all", ...
    "SLmax_deg_all", "SLmax_amp_all");
