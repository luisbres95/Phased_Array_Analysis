% Filename for GIF output

clear; clear all.; clc;
filename = 'E_steer_rotation.gif';

% Setup
num_antennas = 3;
antenna_spacing = 1;
arrow_length = 2;
theta_range = linspace(pi/2, 0, 91); % From 90° to 0°
theta_p = linspace(0, 2*pi, 361); % (Unused here, from original example)

% Create figure
figure('Color', 'w');

for idx = 1:length(theta_range)
    clf;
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

    % Define origin
    origin = [x_positions(2), y_positions(2)];
    theta = theta_range(idx);

    % Draw M_steer (vertical)
    quiver(origin(1), origin(2), 0, arrow_length, 0, 'k', ...
        'LineWidth', 2, 'MaxHeadSize', 0.5);

    text(origin(1)-0.4, origin(2)+arrow_length+0.2, ...
        '$$\vec{M}_{\mathrm{steer}}$$', 'Interpreter', 'latex', 'FontSize', 14);

    % Draw E_steer (rotating)
    quiver(origin(1), origin(2), arrow_length*cos(theta), arrow_length*sin(theta), 0, ...
        'Color', [0.4 1 0.4], 'LineWidth', 2, 'MaxHeadSize', 0.5);

    text(origin(1)+arrow_length*cos(theta)+0.2, origin(2)+arrow_length*sin(theta), ...
        '$$\vec{E}_{\mathrm{steer}}$$', 'Interpreter', 'latex', 'FontSize', 14);

    % Custom Delta theta key (static)
    cm_to_units = 5*0.38;
    x_shift = -cm_to_units;
    box_origin = [3.6 + x_shift, 3];
    box_width = 1.0;
    box_height = 0.5;
    rectangle('Position', [box_origin, box_width, box_height], ...
              'EdgeColor', 'k', 'LineWidth', 1);

    key_len = 0.15;
    L_origin = box_origin + [0.15, 0.15];
    plot([L_origin(1), L_origin(1)], ...
         [L_origin(2), L_origin(2)+key_len], ...
         'k', 'LineWidth', 2);
    plot([L_origin(1), L_origin(1)+key_len], ...
         [L_origin(2), L_origin(2)], ...
         'Color', [0.4 1 0.4], 'LineWidth', 2);

    text(L_origin(1)+key_len+0.1, L_origin(2)+0.03, ...
         '$$\Delta\theta$$', 'Interpreter', 'latex', ...
         'FontSize', 14, 'HorizontalAlignment', 'left');

    % title(sprintf('\\theta Steering Angle = %d°', round(rad2deg(theta))), 'FontSize', 12);

    hold off;
    drawnow;

    % Capture frame for GIF
    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    if idx == 1
        imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.08);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.08);
    end
end

disp('GIF saved successfully.');
