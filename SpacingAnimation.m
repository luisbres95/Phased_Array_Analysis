% spacing_modulation_animation.m
clc; clear; close all;

% Parameters
N = 8; % Number of antennas
f = 300e6; % Frequency in Hz
c = 3e8; % Speed of light in m/s
lambda = c / f; % Wavelength
theta = 0:0.5:360; % Full angular range
k = 2 * pi / lambda; % Wave number

% Isotropic Antenna Element Pattern
E_theta = ones(size(theta));

% Define spacing modulation: from 2λ to 0.5λ (30 steps)
num_steps = 30;
spacing_multiples = linspace(2, 0.5, num_steps); % Spacing in multiples of λ

% Create figure
spacing_fig = figure;
filename = 'spacing_modulation_animation.gif'; % GIF file

% Fixed axis limits for antenna geometry (based on max spacing)
max_spacing = max(spacing_multiples) * lambda;
max_extent = ((N - 1) / 2) * max_spacing;
x_lim = max_extent + 0.1 * lambda; % Add small margin
y_lim = 0.5; % Vertical limits for symmetry

for step = 1:num_steps
    figure(spacing_fig);
    clf;

    % Current spacing
    spacing_lambda = spacing_multiples(step);
    d = spacing_lambda * lambda;

    % --- POLAR PLOT (Top 2 rows) ---
    polarAx = subplot(3, 3, [1 2 3 4 5 6], polaraxes);
    hold on;
    title(polarAx, sprintf('Antenna Array Pattern at: %.2fλ spacing', spacing_lambda));

    % Uniform amplitudes
    amplitudes = ones(1, N);

    % Compute array factor
    AF = zeros(size(theta));
    for n = 1:N
        AF = AF + amplitudes(n) * exp(1j * k * d * ((n - 1) - (N-1)/2) * sind(theta - 90));
    end
    AF = abs(AF) / max(abs(AF));
    TotalPattern = AF .* sqrt(E_theta);
    TotalPattern = TotalPattern / max(TotalPattern);

    polarplot(polarAx, deg2rad(theta), TotalPattern, 'LineWidth', 1.5);

    % --- ANTENNA GEOMETRY PLOT (Bottom row) ---
    ax2 = subplot(3, 3, [7 8 9]);
    antenna_positions = ((0:N-1) - (N-1)/2) * d; % Centered around 0
    y_coords = zeros(1, N); % y = 0 for linear array

    scatter(ax2, antenna_positions, y_coords, 80, 'filled', 'b');
    xlim(ax2, [-x_lim x_lim]); % Fixed axis range centered at 0
    ylim(ax2, [-y_lim y_lim]); % Fixed vertical range
    title(ax2, 'Antenna Element Positions');
    xlabel(ax2, 'x [m]');
    ylabel(ax2, 'y [m]');
    grid(ax2, 'on');
    % axis(ax2, 'equal');

    drawnow;

    % Create GIF frame
    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    if step == 1
        imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.4);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.4);
    end

    pause(0.2);
end
