clc; clear; clear all.;
% === Constants and Substrate ===
freq = 8.13e9;           % Center frequency (Hz)
h = 0.8e-3;              % Substrate height
er = 4.3;                % Dielectric constant
d = dielectric('FR4');
d.EpsilonR = er;
% d.LossTangent=0.025;
% === Patch Dimensions ===
L = 8.05e-3;
W = 11.685586090982e-3;
Lg = L + 10*h;
Wg = W + 10*h;
% === Frequency Sweep ===
freq_range = linspace(7.5e9, 9e9, 20);
% Create patch antenna with given feed offset
patchAnt = patchMicrostrip("Height", h, ...
                               "Length", L, ...
                               "Width", W, ...
                               "GroundPlaneLength", Lg, ...
                               "GroundPlaneWidth", Wg, ...
                               "Substrate", d, ...
                               "FeedOffset", [-0.637*L/2,0]);

% === Feed Offset Sweep Settings ===
offset_ratios = linspace(0, -0.85, 10);  % From center to near edge
s11_all = zeros(length(freq_range), length(offset_ratios));  % Store S11 traces

figure('Name','S11 Sweep');
hold on;

for i = 1:length(offset_ratios)
    offset_x = offset_ratios(i) * L / 2;  % Convert ratio to physical offset
    feed = [offset_x, 0];
    
    % Create patch antenna with given feed offset
    patchAnt = patchMicrostrip("Height", h, ...
                               "Length", L, ...
                               "Width", W, ...
                               "GroundPlaneLength", Lg, ...
                               "GroundPlaneWidth", Wg, ...
                               "Substrate", d, ...
                               "FeedOffset", feed);
    
    % Compute S-parameters
    s = sparameters(patchAnt, freq_range, 50);
    
    % Extract and store S11 in dB
    s11_dB = 20*log10(abs(s.Parameters(1,1,:)));
    s11_dB = reshape(s11_dB, [], 1);
    s11_all(:, i) = s11_dB;
    
    % Plot S11
    plot(freq_range/1e9, s11_dB, 'DisplayName', ...
        sprintf('Offset = %.3f·L/2', offset_ratios(i)));
end

grid on;
xlabel('Frequency (GHz)');
ylabel('S_{11} (dB)');
title('S_{11} vs Frequency for Different Feed Offsets');
legend show;
hold off;

%%
figure(2)
hold on

% Plot each trace individually with its legend name
h = gobjects(length(offset_ratios), 1); % Store line handles
for i = 1:length(offset_ratios)
    h(i) = plot(freq_range/1e9, s11_all(:, i), 'LineWidth', 2, ...
        'DisplayName', sprintf('Offset = %.3f·L/2', offset_ratios(i)));
end

grid on;
xlabel('Frequency (GHz)');
ylabel('S_{11} (dB)');
title('S_{11} vs Frequency for Different Feed Offsets');
lgd = legend('show');

% Make legend clickable to highlight lines
lgd.ItemHitFcn = @(src, evt) toggleHighlight(evt);

hold off

% --- Helper function to toggle highlight ---
function toggleHighlight(evt)
    if strcmp(evt.Peer.LineWidth, '2')  % If normal, make bold
        evt.Peer.LineWidth = 4;
        evt.Peer.Color = [1 0 0];       % Highlight color (red)
    else
        evt.Peer.LineWidth = 2;         % Reset
        evt.Peer.Color = [0 0 1];       % Original color (blue)
    end
end
