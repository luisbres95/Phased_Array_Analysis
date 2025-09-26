% Main Lobe and SideLobe Iteration - Random Array Version (X-band)
clear; clear all; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'

% General Parameters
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
fcX = 8.4145e9; % X-band frequency
c = physconst('LightSpeed'); % speed of light
k_X = 2*pi*fcX/c; % X-band wave number
lbX = c/fcX;

% Load patch antenna beam pattern
load Ant_Patch_X.mat Ant_Patch_X

ax = rotz(Az_Mech) * roty(90 - El_Mech);
NewAntX = rotpat(Ant_Patch_X, Az, El, ax);
NewAntX_l = 10.^(NewAntX / 10);

% Iteration Parameters
N_values = [1, 4, 9, 16, 25, 36, 49, 64];
minDist = 0.6*lbX; % minimum distance between antennas
r_values = [0.3,0.4,0.5,0.6,0.7,0.8,0.9,1]*5*lbX;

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

    % Generate coordinates
    if N == 1
        x = 0; y = 0; z = 0;
    else
        attempts = 0;
        success = false;
        while ~success && attempts < 10
            try
                [x, y] = GPR(N, r, minDist);
                z = zeros(1, length(x));
                success = true;
            catch
                r = r + 0.1*r; % Increase radius to fit antennas
                attempts = attempts + 1;
            end
        end
        if ~success
            fprintf('Trial %d: Failed to place %d elements even after adjustments. Skipping.\n', trial, N);
            continue;
        end
    end

    % Compute array pattern
    AF = arrayFm(k_X, x, y, z, phi, theta, Az_Elec, El_Elec);
    patt = AF .* NewAntX_l;
    V = 10 * log10(patt);

    V_all{trial} = V;

    if N == 1
        % --- Single element special case ---
        [~, El_ind_rot] = min(abs(El - El_Elec));
        ax1 = rotz(Az_Elec) * roty(-(90 - El_Elec));
        V_rot = rotpat(V, Az, El, ax1);

        [~, Az_ind0] = min(abs(Az - Az_Elec));
        cut_dB = V_rot(:, Az_ind0);
        cut_lin = 10.^(cut_dB / 10);

        % Main lobe
        [ML_lin, MLidx] = max(cut_lin);
        ML = 10*log10(ML_lin);

        % Side lobes (degenerate for 1 element)
        SL = mean(min(V));
        SLmax = mean(min(V));

        % FWHM via linear half-power and closest value
        if ML_lin > 0
            half_lin = ML_lin / 2;
            left_segment = cut_lin(1:MLidx);
            [~, leftRel] = min(abs(left_segment - half_lin));
            leftIdx = leftRel;

            right_segment = cut_lin(MLidx:end);
            [~, rightRel] = min(abs(right_segment - half_lin));
            rightIdx = MLidx + rightRel - 1;

            leftIdx = max(1, min(length(El), leftIdx));
            rightIdx = max(1, min(length(El), rightIdx));

            if rightIdx > leftIdx
                F = El(rightIdx) - El(leftIdx);
            else
                F = 0;
            end
        else
            F = 0;
        end

        % Sky gain average (0–90°)
        northern_idx = find(El >= 0 & El <= 90);
        Vbp_north = V(northern_idx, :);
        Vbp_lin = 10.^(Vbp_north/10);
        average_Vbp = mean(Vbp_lin(:));
        sky = 10*log10(pi*average_Vbp/2);

        % SLHP
        SLhp_data = SLHP(V, Az, Az_Elec, El, El_Elec, y);
        SLhp = SLhp_data.SLhp_sum;
        Omegahp = SLhp_data.Omega_sidelobe;

    else
        % --- General case N > 1 ---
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

%% Plot results
figure('Name','Summary - Random X-band Array')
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
ylim([-10 40])
legend({'ML [dBi]', '\langleSL(\phi)\rangle [dBi]', 'MLC ratio [dBi]',...
    'SL_{max} [dBi]', 'BW_{HP} [\circ]', 'N_{SL>HP} [peaks]', '\Omega_{SL>HP} [sr]'},...
    "Location", "northeast", "FontSize", 10, "NumColumns", 2);
xticks(1:length(N_values));
xticklabels(arrayfun(@num2str, N_values, 'UniformOutput', false));
hold off

save('Data_Rand_X.mat',"ML_series","SL_series","sky_series","SLmax_series","F_series","SLhp_series",...
     "Omehahp_series")

% %%
% % filename = 'IterElemSweep.gif';
% figure(3);
% 
% for trial = 1:length(N_values)
%     if isempty(V_all{trial})
%         continue; % Skip empty trials
%     end
% 
%     clf;
%     V_trial = V_all{trial};
%     CBPslicePlotter(V_trial, Az, El, dEl, 0, 'b'); 
%     title(sprintf('Number of elements = %d', N_values(trial)));
%     drawnow;
% 
%     frame = getframe(gcf);
%     im = frame2im(frame);
%     [imind, cm] = rgb2ind(im, 256);
% 
%     % % Ensuring consistent delay for all frames
%     % if trial == 1
%     %     imwrite(imind, cm, filename, 'gif', 'LoopCount', inf, 'DelayTime', 1);
%     % else
%     %     imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 1);
%     % end
% end
% 
