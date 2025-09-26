% 3D Arrow Sweep + Single Static Antenna
close all; clear; clc;

% Parameters
azimuths = 0:45:315;                % Azimuth angles (degrees)
elevations = 90:-5:0;               % Elevation angles (degrees)
r = 1;                              % Arrow length
gifFile = 'arrow_sweep_one_antenna.gif';
delay = 0.1;

% Antenna parameters
antenna_spacing = 1;

% Only first antenna
x_positions = 0;
y_positions = 0;
z_positions = 0;

% Trail storage
tip_x = [];
tip_y = [];
tip_z = [];

% Setup figure
fig = figure('Color', 'w');
axis equal;
grid on;
xlabel('X'); ylabel('Y'); zlabel('Z');
axis([-1 1 -1 1 0 2]);
view(3);

frameIdx = 1;
for az = azimuths
    for el = elevations
        clf;
        hold on;
        axis([-1 1 -1 1 0 2]);
        xlabel('X'); ylabel('Y'); zlabel('Z');
        set(gca, 'XTickLabel', []);
        set(gca, 'YTickLabel', []);
        set(gca, 'ZTickLabel', []);
        grid on;
        view(45,30); % fixed 3D view
        
        title(sprintf('Azimuth: %d°, Elevation: %d°', az, el), 'FontSize', 12);

        % Draw single antenna at origin
        x = x_positions;
        y = y_positions;
        z = z_positions;
        plot3([x x], [y y], [0 0.5], 'k', 'LineWidth', 4);    % vertical stick
        plot3([x-0.3 x+0.3], [y y], [0.5 0.5], 'k', 'LineWidth', 4); % top cross

        % Arrow sweeping
        theta = deg2rad(el);
        phi = deg2rad(az);
        x_arrow = r * cos(theta) * cos(phi);
        y_arrow = r * cos(theta) * sin(phi);
        z_arrow = r * sin(theta);

        % Draw the green arrow
        quiver3(0, 0, 0, x_arrow, y_arrow, z_arrow, 0, 'Color', [0 0.8 0], ...
            'LineWidth', 2, 'MaxHeadSize', 0.3);

        % Keep trail
        tip_x(end+1) = x_arrow;
        tip_y(end+1) = y_arrow;
        tip_z(end+1) = z_arrow;

        plot3(tip_x, tip_y, tip_z, 'b.-', 'LineWidth', 1.5);

        % break trail between sweeps
        if el == elevations(end)
            tip_x(end+1) = NaN;
            tip_y(end+1) = NaN;
            tip_z(end+1) = NaN;
        end

        drawnow;

        % GIF
        frame = getframe(fig);
        img = frame2im(frame);
        [A,map] = rgb2ind(img,256);
        if frameIdx == 1
            imwrite(A,map,gifFile,'gif','LoopCount',Inf,'DelayTime',delay);
        else
            imwrite(A,map,gifFile,'gif','WriteMode','append','DelayTime',delay);
        end
        frameIdx = frameIdx + 1;
    end
end

disp(['GIF saved as "', gifFile, '".']);
