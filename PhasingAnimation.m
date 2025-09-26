% phase_animation.m
clc; clear; close all;

% Parameters
N = 8; % Number of antennas
f = 300e6; % Frequency in Hz
c = 3e8; % Speed of light in m/s
lambda = c / f; % Wavelength
d = lambda / 2; % Element spacing
theta = 0:0.5:360; % Angular range
k = 2 * pi / lambda; % Wave number

% Isotropic Antenna Element Pattern
E_theta = ones(size(theta));

% Use uniform amplitudes
final_amplitudes = ones(1, N);

% Figure and animation settings
phase_fig = figure;
filename = 'phase_animation.gif';

initial_elevation = 90; % Start angle
final_elevation = 0;    % End angle
num_steps = 20;

elevation_angles = linspace(initial_elevation, final_elevation, num_steps);

for step = 1:num_steps
    figure(phase_fig); clf;
    
    % --- POLAR PLOT (TOP TWO ROWS) ---
    polarAx = subplot(3, 3, [1 2 3 4 5 6], polaraxes);
    hold on;
    title(polarAx, 'Antenna Beam Pattern');

    % Current elevation angle and phase shift
    elevation_angle = elevation_angles(step);
    phases = -k * d * (0:N-1) * cosd(elevation_angle);

    % Convert phases to degrees then to π units
    phases_deg = rad2deg(phases);
    phases_deg = mod(phases_deg + 180, 360) - 180;
    phases_pi = phases_deg / 180;

    % Compute array factor
    AF = zeros(size(theta));
    for n = 1:N
        AF = AF + final_amplitudes(n) .* exp(1j * (k * d * (n - 1) * cosd(theta) + phases(n)));
    end
    AF = abs(AF) / max(abs(AF));
    TotalPattern = AF .* sqrt(E_theta);
    TotalPattern = TotalPattern / max(TotalPattern);

    % Plot the polar pattern
    polarplot(polarAx, deg2rad(theta), TotalPattern, 'LineWidth', 1);

    % --- BAR PLOT (BOTTOM ROW) ---
    ax2 = subplot(3, 3, [7 8 9]);
    bar(ax2, phases_pi, 'FaceColor', 'r');
    ax2.YLim = [-1 1];
    xlabel('Antenna Index');
    ylabel('Phase (\pi)');
    title(ax2, 'Antenna Phase Shifts');
    grid on;

    drawnow;

    % GIF capture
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




% % phase_animation.m
% clc; clear; close all;
% 
% % Parameters
% N = 8; % Number of antennas
% f = 300e6; % Frequency in Hz (example: 300 MHz)
% c = 3e8; % Speed of light in m/s
% lambda = c / f; % Compute resonant wavelength
% d = lambda/2; % Element spacing
% theta = 0:0.5:180; % Angular range (azimuth)
% k = 2*pi/lambda; % Wave number
% 
% % **Isotropic Antenna Element Pattern**
% E_theta = ones(size(theta)); % Constant element pattern (isotropic)
% 
% % Use uniform amplitudes for simplicity
% final_amplitudes = ones(1, 8);  % Uniform amplitude distribution
% 
% % Phase Shift Animation (Separate Figure)
% phase_fig = figure;
% 
% % Initial and Final Elevation Angles
% initial_elevation = 90; % Start steering at 90 degrees elevation
% final_elevation = 0;    % End steering at 0 degrees elevation
% num_steps = 20;         % Number of steps for the animation
% 
% % Calculate elevation angles for beam steering
% elevation_angles = linspace(initial_elevation, final_elevation, num_steps); % Elevation angles to steer the beam
% 
% % GIF file setup
% filename = 'phase_animation.gif'; % Name of the GIF file
% 
% for step = 1:num_steps
%     figure(phase_fig); % Ensure we are working with the phase shift figure
%     clf; % Clear the phase shift figure at each step
% 
%     % Subplot layout: 1 row, 2 columns
%     polarAx = subplot(1, 2, 1, polaraxes); % Left subplot: Polar plot
%     hold on;
%     ax2 = subplot(1, 2, 2); % Right subplot: Bar plot
% 
%     title(polarAx, 'Antenna Beam Pattern');
% 
%     % Calculate the required phase shifts for the current elevation angle
%     elevation_angle = elevation_angles(step); % Current elevation angle
%     phases = -k * d * (0:N-1) * cosd(elevation_angle); % Phase shifts for elevation steering
% 
%     % Normalize phases to the range [-180, 180] degrees
%     phases_deg = rad2deg(phases); % Convert to degrees
%     phases_deg = mod(phases_deg + 180, 360) - 180; % Wrap to [-180, 180] degrees
% 
%     % Display phases in terms of π
%     phases_pi = phases_deg / 180; % Convert to multiples of π
% 
%     % Compute Array Factor with updated phase shifts
%     AF = zeros(size(theta));
%     for n = 1:N
%         % Use final_amplitudes and updated phases
%         AF = AF + final_amplitudes(n) .* exp(1j * (k * d * (n - 1) * cosd(theta) + phases(n))); % Tilted pattern with phase shifts
%     end
%     AF = abs(AF) / max(abs(AF)); % Normalize the Array Factor
% 
%     % Combine with Isotropic Element Pattern
%     TotalPattern = AF .* sqrt(E_theta);
%     TotalPattern = TotalPattern / max(TotalPattern); % Normalize
% 
%     % Update polar plot
%     polarplot(polarAx, deg2rad(theta), TotalPattern, 'LineWidth', 2);
% 
%     % **Plot phase shifts on the bar plot (in terms of π)**
%     bar(ax2, phases_pi, 'FaceColor', 'r');  % Bar plot for phase shifts in terms of π
%     ax2.YLim = [-1, 1]; % Set y-axis limits to match [-π, π]
%     title(ax2, 'Antenna Phase Shifts (in terms of π)');
%     xlabel('Antenna Index'); ylabel('Phase (π)');
%     grid on;
% 
%     drawnow;
% 
%     % Capture the current figure as an image
%     frame = getframe(gcf);
%     im = frame2im(frame);           % Convert frame to image
%     [imind, cm] = rgb2ind(im, 256); % Convert image to indexed color
% 
%     % Write to GIF file
%     if step == 1
%         imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.2);
%     else
%         imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.2);
%     end
% 
%     pause(0.2);
% end