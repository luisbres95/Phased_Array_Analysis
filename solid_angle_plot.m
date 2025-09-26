function  solid_angle_plot(OmegaSL,Vbp_new_lin)
% Given solid angle in steradians
omega = OmegaSL;



% Calculate half-angle of the cone (theta_s)
theta_s = acos(1 - omega / (2 * pi));

% Generate cone in spherical coordinates
phi_s = linspace(0, 2*pi, 100); % Azimuth angle (phi_s)
r = linspace(0, 1, 50);         % Radial distance

[Phi_s, R] = meshgrid(phi_s, r);
X = R .* sin(theta_s) .* cos(Phi_s);
Y = R .* sin(theta_s) .* sin(Phi_s);
Z = R .* cos(theta_s);

% ---- Simulated Data for Vbp_new_lin (replace with real data) ----
dAz=1; %azimuith array step
dEl=0.5; %elevation array step
Az=-180:dAz:180; %azimuth array
El=-90:dEl:90; %elevation array
[Az_grid, El_grid] = meshgrid(Az, El);

% Example beam pattern data (Gaussian for demonstration)

Vbp_new_dB = 10 * log10(Vbp_new_lin); % Convert to dB scale




% Plot Solid Angle Cone
surf(X, Y, Z, 'FaceAlpha', 0.5, 'EdgeColor', 'none', 'FaceColor', [0.7, 0.2, 0.2]); 
hold on;

% Plot a Sphere for Reference
[xs, ys, zs] = sphere(50);
surf(xs, ys, zs, 'FaceAlpha', 0.1, 'EdgeColor', 'none', 'FaceColor', [0.5, 0.5, 0.5]);
% Make eps values fully transparent, others opaque
alpha_mask = double(Vbp_new_lin > eps); % 1 for data, 0 for eps
scale_factor = 1.5; % Scale for better alignment with the cone
surf(scale_factor * cosd(Az_grid) .* cosd(El_grid), ...
         scale_factor * sind(Az_grid) .* cosd(El_grid), ...
         scale_factor * sind(El_grid), ...
         Vbp_new_dB, ...
         'EdgeColor', 'none', ...
         'FaceAlpha', 'flat', ...            % Enable per-face transparency
         'AlphaData', alpha_mask, ...        % Apply transparency mask
         'AlphaDataMapping', 'none');        % Use raw alpha values (0 or 1)


% % Axis Lines for Reference
% plot3([0, 0], [0, 0], [0, 1.5], 'k', 'LineWidth', 2);                         % Z-axis
% plot3([0, 1.5*sin(theta_s)], [0, 0], [0, 1.5*cos(theta_s)], 'r', 'LineWidth', 2); % X-Z projection
% plot3([0, 0], [0, 1.5*sin(theta_s)], [0, 1.5*cos(theta_s)], 'g', 'LineWidth', 2); % Y-Z projection

% Formatting
axis equal;
xlabel('X'); ylabel('Y'); zlabel('Z');
title(['Solid Angle & Beam Pattern (', num2str(omega/pi), '\pi sr)']);
colormap jet;
colorbar; % Colorbar for Vbp_new_dB
grid on;
view(45, 30); % Adjust view for better visualization

end