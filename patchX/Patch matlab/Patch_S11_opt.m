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

% === Frequency Sweep ===
freq_range = linspace(7.5e9, 9e9, 20);

% Create single patch antenna element
patchAnt = patchMicrostrip("Height", h, ...
    "Length", L, ...
    "Width", W, ...
    "GroundPlaneLength", Lg, ...
    "GroundPlaneWidth", Wg, ...
    "Substrate", d, ...
    "FeedOffset", [-0.566666666666667*L/2,0]);

% === General Parameters ===
c = physconst('LightSpeed');
lbX = c / freq; % wavelength in free space

% === Array spacing trials ===
spacings = [0.6, 1.5, 2] * lbX;
colors = lines(numel(spacings)); % MATLAB default color set

% Preallocate storage arrays
S11_X  = zeros(numel(spacings), numel(freq_range));
S21_X  = zeros(numel(spacings), numel(freq_range));
S12_X  = zeros(numel(spacings), numel(freq_range));

S11_Y  = zeros(numel(spacings), numel(freq_range));
S21_Y  = zeros(numel(spacings), numel(freq_range));
S12_Y  = zeros(numel(spacings), numel(freq_range));

S11_D  = zeros(numel(spacings), numel(freq_range));
S21_D  = zeros(numel(spacings), numel(freq_range));
S12_D  = zeros(numel(spacings), numel(freq_range));

% ===========================
% X-AXIS TRIALS
% ===========================
figure('Name','X-axis S-parameters'); hold on;
for idx = 1:numel(spacings)
    s = spacings(idx);
    pos = [0 0 0; s 0 0];
    arr = conformalArray('Element', patchAnt, ...
                         'ElementPosition', pos, ...
                         'Reference', 'feed');
    sparam = sparameters(arr, freq_range, 50);
    S11 = 20*log10(abs(sparam.Parameters(1,1,:)));
    S21 = 20*log10(abs(sparam.Parameters(2,1,:)));
    S12 = 20*log10(abs(sparam.Parameters(1,2,:)));

    % Store into workspace variables
    S11_X(idx,:) = S11(:);
    S21_X(idx,:) = S21(:);
    S12_X(idx,:) = S12(:);

    % Plot
    plot(freq_range/1e9, S11(:), '-', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S11', s/lbX));
    plot(freq_range/1e9, S21(:), '--', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S21/S12', s/lbX));
end
grid on; xlabel('Frequency (GHz)'); ylabel('Magnitude (dB)');
title('X-axis S-parameters (2-element array)');
legend('show'); hold off;

% ===========================
% Y-AXIS TRIALS
% ===========================
figure('Name','Y-axis S-parameters'); hold on;
for idx = 1:numel(spacings)
    s = spacings(idx);
    pos = [0 0 0; 0 s 0];
    arr = conformalArray('Element', patchAnt, ...
                         'ElementPosition', pos, ...
                         'Reference', 'feed');
    sparam = sparameters(arr, freq_range, 50);
    S11 = 20*log10(abs(sparam.Parameters(1,1,:)));
    S21 = 20*log10(abs(sparam.Parameters(2,1,:)));
    S12 = 20*log10(abs(sparam.Parameters(1,2,:)));

    S11_Y(idx,:) = S11(:);
    S21_Y(idx,:) = S21(:);
    S12_Y(idx,:) = S12(:);

    plot(freq_range/1e9, S11(:), '-', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S11', s/lbX));
    plot(freq_range/1e9, S21(:), '--', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S21/S12', s/lbX));
end
grid on; xlabel('Frequency (GHz)'); ylabel('Magnitude (dB)');
title('Y-axis S-parameters (2-element array)');
legend('show'); hold off;

% ===========================
% DIAGONAL TRIALS
% ===========================
figure('Name','Diagonal S-parameters'); hold on;
for idx = 1:numel(spacings)
    s = spacings(idx);
    pos = [0 0 0; s s 0];
    arr = conformalArray('Element', patchAnt, ...
                         'ElementPosition', pos, ...
                         'Reference', 'feed');
    sparam = sparameters(arr, freq_range, 50);
    S11 = 20*log10(abs(sparam.Parameters(1,1,:)));
    S21 = 20*log10(abs(sparam.Parameters(2,1,:)));
    S12 = 20*log10(abs(sparam.Parameters(1,2,:)));

    S11_D(idx,:) = S11(:);
    S21_D(idx,:) = S21(:);
    S12_D(idx,:) = S12(:);

    plot(freq_range/1e9, S11(:), '-', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S11', s/lbX));
    plot(freq_range/1e9, S21(:), '--', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S21/S12', s/lbX));
end
grid on; xlabel('Frequency (GHz)'); ylabel('Magnitude (dB)');
title('Diagonal S-parameters (2-element array)');
legend('show'); hold off;


%%
% ===========================
% X-AXIS TRIALS
% ===========================
figure('Name','X-axis S-parameters');hold on; 
for idx = 1:numel(spacings)
  
    s = spacings(idx);
    % Solid line for S11
    plot(freq_range/1e9, S11_X(idx,:), '-', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{11}', s/lbX));
    % Dashed line for S21
    plot(freq_range/1e9, S21_X(idx,:), '--', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{21}', s/lbX));
    % % Dashed line for S21
    % plot(freq_range/1e9, S12_X(idx,:), '--', 'Color', colors(idx,:), ...
    %     'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{12}', s/lbX));
end
grid on;
xlabel('Frequency (GHz)');
ylabel('Magnitude (dB)');
title('X-axis S-parameters (2-element array)');
legend('show');
hold off

% ===========================
% Y-AXIS TRIALS
% ===========================
figure('Name','Y-axis S-parameters');hold on;
for idx = 1:numel(spacings)
    
    s = spacings(idx);
    plot(freq_range/1e9, S11_Y(idx,:), '-', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{11}', s/lbX));
    plot(freq_range/1e9, S21_Y(idx,:), '--', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{21}', s/lbX));
    % plot(freq_range/1e9, S12_Y(idx,:), '--', 'Color', colors(idx,:), ...
    %     'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{12}', s/lbX));
end
grid on;
xlabel('Frequency (GHz)');
ylabel('Magnitude (dB)');
title('Y-axis S-parameters (2-element array)');
legend('show');
hold off

% ===========================
% DIAGONAL TRIALS
% ===========================
figure('Name','Diagonal S-parameters'); hold on;
for idx = 1:numel(spacings)
    
    s = spacings(idx);
    plot(freq_range/1e9, S11_D(idx,:), '-', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{11}', s/lbX));
    plot(freq_range/1e9, S21_D(idx,:), '--', 'Color', colors(idx,:), ...
        'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{21}', s/lbX));
    % plot(freq_range/1e9, S12_D(idx,:), '--', 'Color', colors(idx,:), ...
    %     'LineWidth', 2, 'DisplayName', sprintf('%.1f λ - S_{12}', s/lbX));
end
grid on;
xlabel('Frequency (GHz)');
ylabel('Magnitude (dB)');
title('Diagonal S-parameters (2-element array)');
legend('show');
hold off