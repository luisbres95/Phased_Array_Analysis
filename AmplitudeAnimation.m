% amplitude_animation.m
clc; clear; close all;

% Parameters
N = 8; % Number of antennas
f = 300e6; % Frequency in Hz
c = 3e8; % Speed of light in m/s
lambda = c / f; % Wavelength
d = lambda / 2; % Element spacing
theta = 0:0.5:180; % Angular range
k = 2 * pi / lambda; % Wave number

% Isotropic Antenna Element Pattern
E_theta = ones(size(theta)); % Constant element pattern

% Store amplitudes at each step
all_amplitudes = zeros(20, N);

% Create figure
amp_fig = figure;

% GIF setup
filename = 'amplitude_animation.gif';

for step = 1:20
    figure(amp_fig);
    clf; % Clear figure
    
    % --- POLAR PLOT ---
    polarAx = subplot(3, 3, [1 2 3 4 5 6], polaraxes); % Top two rows
    hold on;
    title(polarAx, 'Antenna Beam Pattern');

    % --- BAR PLOT ---
    ax2 = subplot(3, 3, [7 8 9]); % Bottom row

    % Transition calculation
    transition_steps = 20;
    alpha = min(1, (mod(step, 2 * transition_steps) / transition_steps));

    % Amplitude distribution
    uniform_amplitude = ones(1, N);
    gaussian_amplitude = exp(-((1:N) - (N+1)/2).^2 / (2*(N/4)^2));
    amplitudes = (1 - alpha) * uniform_amplitude + alpha * gaussian_amplitude;
    amplitudes = amplitudes / max(amplitudes); % Normalize

    if alpha == 1
        amplitudes(1) = 0;
        amplitudes(end) = 0;
    end

    all_amplitudes(step, :) = amplitudes;

    % Plot bar chart
    bar(ax2, 1:N, amplitudes, 'FaceColor', 'b');
    ax2.YLim = [0 1];
    grid(ax2, 'on');
    xlabel(ax2, 'Antenna Index');
    ylabel(ax2, 'Amplitude');
    title(ax2, 'Antenna Weights');

    % Compute array factor
    AF = zeros(size(theta));
    for n = 1:N
        AF = AF + amplitudes(n) * exp(1j * k * d * (n - 1) * sind(theta - 90));
    end
    AF = abs(AF) / max(abs(AF));

    % Total pattern
    TotalPattern = AF .* sqrt(E_theta);
    TotalPattern = TotalPattern / max(TotalPattern);

    % Plot polar
    polarplot(polarAx, deg2rad(theta), TotalPattern, 'LineWidth', 1);
    drawnow;

    % Create GIF frame
    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    if step == 1
        imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.2);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.2);
    end

    pause(0.2);
end


