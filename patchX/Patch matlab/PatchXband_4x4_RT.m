clc; clear; close all;



% === Constants and Substrate ===
freq = 8.13e9;           % Center frequency (Hz)
h = 0.8e-3;              % Substrate height
er = 4.3;                % Dielectric constant
d = dielectric('FR4');
d.EpsilonR = er;

% === Patch Dimensions ===
L = 8.05e-3;
W = 11.685586090982e-3;
Lg = L + 10*h;
Wg = W + 10*h;
feed = [-0.566666666666667*L/2, 0];

% === Frequency Sweep ===
freq_range = linspace(7.5e9, 9e9, 20);

% Create single patch antenna element
patchAnt = patchMicrostrip("Height", h, ...
    "Length", L, ...
    "Width", W, ...
    "GroundPlaneLength", Lg, ...
    "GroundPlaneWidth", Wg, ...
    "Substrate", d, ...
    "FeedOffset", feed);

mesh(patchAnt,MaxEdgeLength=0.1)

% === General Parameters ===
c = physconst('LightSpeed');
lb = c / freq; % wavelength in free space

% === Array spacing trials ===
spacings = [0.6, 2] * lb;
colors = lines(numel(spacings)); % MATLAB default color set

% Preallocate storage: S_all{idx} will hold 4×4×Nfreq array
S_all = cell(numel(spacings),1);

% ===========================
% Build arrays and compute S-parameters
% ===========================
for idx = 1:numel(spacings)
    s = spacings(idx);
    
    % Position of 4 elements in a 2x2 grid
    pos = [0    0    0;
           s    0    0;
           0    s    0;
           s    s    0];
    
    arr = conformalArray('Element', patchAnt, ...
                         'ElementPosition', pos, ...
                         'Reference', 'origin');
    
    % Get S-parameters (4x4xNfreq)
    sparam = sparameters(arr, freq_range, 50);
    S_all{idx} = 20*log10(abs(sparam.Parameters)); % store in dB
end
%%
% ===========================
% Plot S11 and its transmissions for each spacing
% ===========================
for idx = 1:numel(spacings)
    s = spacings(idx);
    figure('Name', sprintf('S11 and transmissions - %.1f λ', s/lb));
    hold on;
    
    % S11
    plot(freq_range/1e9, squeeze(S_all{idx}(1,1,:)), '-', ...
        'Color', colors(idx,:), 'LineWidth', 2, ...
        'DisplayName', sprintf('S_{11} (%.1f λ)', s/lb));
    
    % Transmission coefficients from port 1 to others
    plot(freq_range/1e9, squeeze(S_all{idx}(2,1,:)), '--', ...
        'Color', [0 0.6 0], 'LineWidth', 2, ...
        'DisplayName', sprintf('S_{21} (%.1f λ)', s/lb));
    
    plot(freq_range/1e9, squeeze(S_all{idx}(3,1,:)), '--', ...
        'Color', [0.85 0.33 0.1], 'LineWidth', 2, ...
        'DisplayName', sprintf('S_{31} (%.1f λ)', s/lb));
    
    plot(freq_range/1e9, squeeze(S_all{idx}(4,1,:)), '--', ...
        'Color', [0.49 0.18 0.55], 'LineWidth', 2, ...
        'DisplayName', sprintf('S_{41} (%.1f λ)', s/lb));
    
    grid on;
    xlabel('Frequency (GHz)');
    ylabel('Magnitude (dB)');
    title(sprintf('S_{11} and transmission coefficients (Spacing %.1f λ)', s/lb));
    legend('show');
    hold off;
end

% === Access Example ===
% S_all{1}(3,4,:)  -> S_34 vs freq for 0.6 λ
% S_all{2}(2,1,:)  -> S_21 vs freq for 2 λ
