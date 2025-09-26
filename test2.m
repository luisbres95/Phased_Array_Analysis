clc; clear; close all;

% Parameters
num_antennas = 3;
antenna_spacing = 1;
arrow_length = 2;
theta_range = linspace(0, pi/2, 91);  % 0° to 90° clockwise

steps_to_plot = [1, round(length(theta_range)/2)];  % First and last frames

for idx = steps_to_plot
    figure('Color', 'w');
    hold on;
    axis equal;
    axis([-1, antenna_spacing*(num_antennas), -1, 4]);
    axis off;

    % Antenna geometry
    x_positions = (0:num_antennas-1) * antenna_spacing;
    y_positions = zeros(1, num_antennas);

    % Rotation angle for antennas and arrows
    theta = theta_range(idx);
    rot_theta = pi/2 - theta;  % Clockwise rotation

    % Draw rotated antennas
    for i = 1:num_antennas
        x = x_positions(i);
        y = y_positions(i);
        dx = 0.5 * cos(rot_theta);
        dy = 0.5 * sin(rot_theta);
        % Antenna stick
        plot([x, x+dx], [y, y+dy], 'k', 'LineWidth', 4);
        % T-bar on top
        t_dx = 0.3 * sin(rot_theta);
        t_dy = -0.3 * cos(rot_theta);
        plot([x+dx - t_dx, x+dx + t_dx], [y+dy - t_dy, y+dy + t_dy], 'k', 'LineWidth', 4);
    end

    % Vectors origin
    origin = [x_positions(2), y_positions(2)];

    % Rotating M_steer vector (black)
    quiver(origin(1), origin(2), arrow_length * cos(rot_theta), arrow_length * sin(rot_theta), ...
        0, 'k', 'LineWidth', 2, 'MaxHeadSize', 0.5);
    text(origin(1)+arrow_length*cos(rot_theta)-0.4, origin(2)+arrow_length*sin(rot_theta)+0.2, ...
        '$$\vec{M}_{\mathrm{steer}}$$', 'Interpreter', 'latex', 'FontSize', 14);

    % Fixed E_steer vector (green dashed)
    quiver(origin(1), origin(2), arrow_length * cos(rot_theta), arrow_length * sin(rot_theta), ...
        0, 'Color', [0.4 1 0.4], 'LineWidth', 2, 'LineStyle', '--', 'MaxHeadSize', 0.5);
    text(origin(1)+arrow_length*cos(rot_theta)+0.2, origin(2)+arrow_length*sin(rot_theta), ...
        '$$\vec{E}_{\mathrm{steer}}$$', 'Interpreter', 'latex', 'FontSize', 14);

    % % Delta theta key
    % cm_to_units = 5 * 0.38;
    % x_shift = -cm_to_units;
    % box_origin = [3.6 + x_shift, 3];
    % rectangle('Position', [box_origin, 1.0, 0.5], 'EdgeColor', 'k', 'LineWidth', 1);
    % 
    % % Δθ symbol (T-like lines)
    % key_len = 0.15;
    % L_origin = box_origin + [0.15, 0.15];
    % plot([L_origin(1), L_origin(1)], [L_origin(2), L_origin(2)+key_len], 'k', 'LineWidth', 2);
    % plot([L_origin(1), L_origin(1)+key_len], [L_origin(2), L_origin(2)], ...
    %      'Color', [0.4 1 0.4], 'LineWidth', 2);
    % text(L_origin(1)+key_len+0.1, L_origin(2)+0.03, ...
    %      '$$\Delta\theta$$', 'Interpreter', 'latex', ...
    %      'FontSize', 14, 'HorizontalAlignment', 'left');

    drawnow;
end
