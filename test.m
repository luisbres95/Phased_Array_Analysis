clc; clear; close all;

% Parameters
num_antennas = 3;
antenna_spacing = 1;
arrow_length = 2;
theta_range = linspace(pi/2, 0, 91); % 90° to 0°
steps_to_plot = [1, round(length(theta_range)/2)]; % First and midpoint frame

% Fixed figure size in pixels: [left, bottom, width, height]
fig_position = [100, 100, 600, 500];  % Change width/height as needed

for idx = steps_to_plot
    fig = figure('Color', 'w', 'Position', fig_position);  % Fixed size
    hold on;
    axis equal;
    axis([-1, antenna_spacing*(num_antennas), -1, 4]);
    axis off;

    % Antenna positions
    x_positions = (0:num_antennas-1) * antenna_spacing;
    y_positions = zeros(1, num_antennas);

    % Draw antennas
    for i = 1:num_antennas
        x = x_positions(i);
        y = y_positions(i);
        plot([x, x], [y, y+0.5], 'k', 'LineWidth', 4);
        plot([x-0.3, x+0.3], [y+0.5, y+0.5], 'k', 'LineWidth', 4);
    end

    % Arrow origin (middle antenna)
    origin = [x_positions(2), y_positions(2)];
    theta = theta_range(idx);

    % M_steer (vertical)
    quiver(origin(1), origin(2), 0, arrow_length, 0, 'k', ...
        'LineWidth', 2, 'MaxHeadSize', 0.5);
    text(origin(1)-0.4, origin(2)+arrow_length+0.2, ...
        '$$\vec{M}_{\mathrm{steer}}$$', ...
        'Interpreter', 'latex', 'FontSize', 14);

    % E_steer (rotated)
    quiver(origin(1), origin(2), arrow_length*cos(theta), arrow_length*sin(theta), 0, ...
        'Color', [0.4 1 0.4], 'LineWidth', 2, 'MaxHeadSize', 0.5);
    text(origin(1)+arrow_length*cos(theta)+0.2, origin(2)+arrow_length*sin(theta), ...
        '$$\vec{E}_{\mathrm{steer}}$$', ...
        'Interpreter', 'latex', 'FontSize', 14);

    drawnow;
end
