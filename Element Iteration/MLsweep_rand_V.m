%Main Lobe and SideLobe Iteration
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
%General Parameters
minDist=3;
Az_Elec=0; %Electronic Azimuthal Steering
El_Elec=90;  %Electronic Elevation Steering
Az_Mech=0; %Mechanical Azimuthal Steering
El_Mech=90;  %Mechanical Elevation Steering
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
ax = rotz(Az_Mech)*roty(90-El_Mech);
NewAntVHF = rotpat(AntVHF,Az,El,ax);
Az_st_ind=find(Az==Az_Elec);
NewAntVHF_l = 10.^(NewAntVHF/10);

% Iteration Parameters
N_values = [1, 4, 6, 8, 10, 12, 14, 16, 18, 20];
r_values = [0,3, 5, 6.5, 6.5, 6.5, 7.5, 7.5, 7.8, 10];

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

    % Generate linear array coordinates
    if N == 1
        x = 0; y = 0; z = 0;
    else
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
        
        
        
        % SLHP calculations for 1-element
        SLhp_data = SLHP(V, Az, Az_Elec, El, El_Elec, 0);
        SLhp = SLhp_data.SLhp_sum;
        sky = mean(V(:));
        Omegahp = SLhp_data.Omega_sidelobe;
    else
        % Extract pattern metrics for arrays with N > 1
        MLS_data = MSL_extractor(V, Az_Elec, El_Elec, Az, El, y);
        SLhp_data = SLhalfpower(V, Az, Az_Elec, El, El_Elec, y);

        ML = mean(MLS_data.MainLobe);
        SL = 10*log10(mean(10.^(MLS_data.SideLobe/10)));
        SLmax = max(MLS_data.SideLobe);
        F = mean(MLS_data.FWHM);
        
        SLhp = SLhp_data.SLhp_sum;
        sky = SLhp_data.MLC_avg_dB;
        Omegahp = SLhp_data.Omega_sidelobe;
    end

    % Store results
    V_all{trial} = V; % Store for GIF animation
    ML_series = [ML_series, ML];
    SL_series = [SL_series, SL];
    sky_series = [sky_series, sky];
    SLmax_series = [SLmax_series, SLmax];
    F_series = [F_series, F];
    SLhp_series = [SLhp_series, SLhp];
    Omehahp_series = [Omehahp_series, Omegahp];

     fprintf('Trial %d:\nNumber of elements: %d\nSeparation distance: %.2f\nArray baseline Radius: %.2f\n', trial, N, minDist, r);
end



% Plot results
figure(1)
plot(1:length(ML_series), ML_series, 'r', 'LineWidth', 2)
hold on
plot(1:length(ML_series), SL_series, 'b', 'LineWidth', 2)
plot(1:length(ML_series), sky_series, 'm', 'LineWidth', 2)
plot(1:length(ML_series), SLmax_series, 'LineWidth', 2)
plot(1:length(ML_series), F_series, 'LineWidth', 2)
plot(1:length(ML_series), SLhp_series, 'LineWidth', 2)
plot(1:length(ML_series), Omehahp_series, 'LineWidth', 2)
grid
xlabel('Number of Elements of Array', 'FontSize', 15)
ylabel('Amplitude', 'FontSize', 15)
ylim([-5 35])
legend({'ML [dBi]', '\langleSL(\phi)\rangle [dBi]', 'MLC ratio [dBi]',...
    'SL_{max} [dBi]', 'BW_{HP} [\circ]', 'N_{SL>HP} [peaks]', '\Omega_{SL>HP} [sr]'},...
    "Location", "northeast", "FontSize", 10,'NumColumns',2);
xticks(1:length(N_values));
xticklabels(arrayfun(@num2str, N_values, 'UniformOutput', false));
hold off



save('Data_Rand_V.mat',"ML_series","SL_series","sky_series","SLmax_series","F_series","SLhp_series",...
     "Omehahp_series")

%%
filename = 'IterElemSweepVHF.gif';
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

    % Ensuring consistent delay for all frames
    if trial == 1
        imwrite(imind, cm, filename, 'gif', 'LoopCount', inf, 'DelayTime', 1);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 1);
    end
end