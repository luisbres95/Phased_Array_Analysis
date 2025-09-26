clear; clear all.; clc;
filename = 'EM_steer_rotation.gif';

% Setup
num_antennas = 3;
antenna_spacing = 1;
arrow_length = 2;
theta_range = linspace(0, pi/2, 91); % Clockwise: from vertical (90°) to horizontal (0°)

E_theta = pi/2; % Fixed E_steer angle (90°)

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

    % Clockwise M_steer rotation angle
    theta = theta_range(idx);
    rot_theta = pi/2 - theta; % Start at 90°, rotate clockwise

    % Draw antennas rotated clockwise from vertical
    for i = 1:num_antennas
        x = x_positions(i);
        y = y_positions(i);
        dx = 0.5 * cos(rot_theta); % horizontal component
        dy = 0.5 * sin(rot_theta); % vertical component
        % Antenna stick
        plot([x, x+dx], [y, y+dy], 'k', 'LineWidth', 4);
        % Top "T" bar
        t_dx = 0.3 * sin(rot_theta);
        t_dy = -0.3 * cos(rot_theta);
        plot([x+dx - t_dx, x+dx + t_dx], [y+dy - t_dy, y+dy + t_dy], 'k', 'LineWidth', 4);
    end

    % Origin at central antenna base
    origin = [x_positions(2), y_positions(2)];

    % Rotating M_steer vector (clockwise)
    quiver(origin(1), origin(2), arrow_length * cos(rot_theta), arrow_length * sin(rot_theta), ...
        0, 'k', 'LineWidth', 2, 'MaxHeadSize', 0.5);
    text(origin(1)+arrow_length*cos(rot_theta)-0.4, origin(2)+arrow_length*sin(rot_theta)+0.2, ...
        '$$\vec{M}_{\mathrm{steer}}$$', 'Interpreter', 'latex', 'FontSize', 14);

    % Fixed E_steer vector (green, dashed)
    quiver(origin(1), origin(2), arrow_length * cos(rot_theta), arrow_length * sin(rot_theta), ...
        0, 'Color', [0.4 1 0.4], 'LineWidth', 2, 'MaxHeadSize', 0.5, 'LineStyle', '--');
    text(origin(1)+arrow_length*cos(rot_theta)+0.2, origin(2)+arrow_length*sin(rot_theta), ...
        '$$\vec{E}_{\mathrm{steer}}$$', 'Interpreter', 'latex', 'FontSize', 14);

    % Static Delta theta key box
    cm_to_units = 5*0.38;
    x_shift = -cm_to_units;
    box_origin = [3.6 + x_shift, 3];
    box_width = 1.0;
    box_height = 0.5;
    rectangle('Position', [box_origin, box_width, box_height], ...
              'EdgeColor', 'k', 'LineWidth', 1);

    % Perpendicular lines for Δθ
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

    drawnow;

    % Capture frame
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
