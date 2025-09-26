% Yagi-like Dipole Array Near-Field Beam Pattern
% This script computes and plots the near-field beam pattern of a Yagi-like
% dipole array (driven element plus parasitics) considering resonant frequency
% shifts due to coupling in the near field.

%% Parameters
% Resonant frequency of isolated dipole [Hz]
f0 = 450e6;           % default: corresponds to lambda0 = 0.5 m
% Speed of light [m/s]
c = 3e8;
% Compute isolated resonant wavelength [m]
lambda0 = c / f0;

% Number of dipole elements (driven + parasitic)
N = 5;                     % total dipoles: reflector + directors + driven
% Separation distance between elements [m]
d = 0.25;                  % element spacing

% Define element lengths [m]:
% element 1 = reflector, elements 2 to N-1 = directors, element N = driven
reflector_factor = 1.1;    % reflector longer than half-wave
director_factor  = 0.9;    % directors shorter than half-wave
halfL = lambda0/2;
l = zeros(1,N);
l(1)     = halfL * reflector_factor;        % reflector
l(2:N-1) = halfL * director_factor;         % directors
l(N)     = halfL;                           % driven element

% Near-field coupling shift coefficient (fractional shift per additional element)
shift_coeff = 0.005;

%% Compute shifted resonant wavelength & frequency & frequency
lambda_shifted = lambda0 * (1 + shift_coeff*(N-1));
f0_shifted = 3e8/lambda_shifted;
fprintf('Shifted resonant wavelength: %.4f m (f = %.2f MHz)\n', lambda_shifted, f0_shifted/1e6);

%% Observation grid (near-field region)
rho = linspace(0.1,2,200);  % radial coordinate [m]
z   = linspace(-1,1,200);   % axial coordinate [m]
[R,Z] = meshgrid(rho,z);

%% Field summation
k = 2*pi/lambda_shifted;
E_total = zeros(size(R));
for idx = 1:N
    % axial position of each element (centered about z=0)
    elem_pos = (idx-1)*d - (N-1)*d/2;
    L = l(idx);
    % distance from element to observation point
    dr = sqrt(R.^2 + (Z - elem_pos).^2);
    % approximate dipole contribution (sinusoidal current, near-field term)
    E_elem = (sin(k*L/2)./(k*L/2)) .* (exp(-1i*k*dr)./dr);
    % assume all re-radiate in phase; only driven has feed_phase
    feed_phase = (idx==N)*0;
    E_total = E_total + E_elem * exp(1i*feed_phase);
end

%% Beam intensity & plotting
I = abs(E_total).^2;

% 2D contour in near field
figure;
contourf(R, Z, I, 50, 'LineColor', 'none');
xlabel('Radial \rho (m)'); ylabel('Axial z (m)');
title('Near-Field Beam Pattern'); colorbar; axis equal;

% Beam cut at z=0
[~, i0] = min(abs(z));
figure;
plot(rho, I(i0,:)); grid on;
xlabel('\rho (m)'); ylabel('Intensity |E|^2');
title('Beam Profile at z=0');

%% Elevation cut (field pattern vs. full azimuth-elevation circle) with polar plot
% Choose a constant radial distance r0 in near field for angular cut
r0 = 1.0;   % [m], adjust as needed
% Define elevation angles theta from 0 to 360 degrees for full circle
theta_deg = linspace(0,360,720);
theta = deg2rad(theta_deg);
% Coordinates: rho = r0 * sin(theta), z = r0 * cos(theta)
rho_t = abs(r0 * sin(theta));
z_t   = r0 * cos(theta);
% Interpolate complex field values from E_total(rho,z)
E_theta = interp2(rho, z, E_total, rho_t, z_t);

% Polar plot of full 360° field pattern (magnitude)
figure;
polarplot(theta, abs(E_theta), 'LineWidth',1.5);
title(sprintf('Full Elevation Field Pattern at r = %.1f m', r0));
ax = gca;
ax.ThetaZeroLocation = 'top';      % 0° at upward (z+)
ax.ThetaDir = 'clockwise';         % angles increase clockwise
ax.RLim = [0 max(abs(E_theta))*1.1];    % radial limits
ax.ThetaTick = 0:45:360;           % ticks every 45°
