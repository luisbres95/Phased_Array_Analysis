clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
% Constants and parameters
lambda = 1; % Wavelength (normalized to 1)
d = lambda / 2; % Distance between elements (normalized to lambda)
N_directors = 5; % Number of directors
N_reflectors = 1; % Number of reflectors

% Angle range for beam pattern calculation (theta and phi)
theta = linspace(0, pi, 361); % Elevation angle (0 to pi)
phi = linspace(0, 2*pi, 721); % Azimuthal angle (0 to 2*pi)

% Initialize arrays for electric field components
E_theta_pock = zeros(size(theta));
E_phi_pock = zeros(size(phi));

% Loop through theta and phi angles
for i = 1:length(theta)
    for j = 1:length(phi)
        % Calculate electric field components using Pocklington's method
        [E_theta_pock(i, j), E_phi_pock(i, j)] = calculate_pockington(theta(i), phi(j), lambda, d, N_directors, N_reflectors);
    end
end

% Normalize electric field components
E_theta_pock = E_theta_pock / max(abs(E_theta_pock(:)));
E_phi_pock = E_phi_pock / max(abs(E_phi_pock(:)));

% Normalize E-field magnitude
E_mag = sqrt(abs(E_theta_pock).^2 + abs(E_phi_pock).^2);
E_mag_norm = (E_mag ./ max(max(E_mag)));


[Phi, Theta] = meshgrid(phi, theta);
[x1,y1,z1]=sph2cart(Phi,Theta,E_mag_norm);

% Plot 3D beam pattern using Pocklington's method
figure;
subplot(2,2,1);
polarplot(theta, abs(E_theta_pock(:, end)));
title('Pocklington - Elevation (Theta)');
subplot(2,2,2);
polarplot(phi, abs(E_phi_pock(end, :)));
title('Pocklington - Azimuthal (Phi)');
subplot(2,2,[3 4]);
surf(x1,y1,z1);
colormap turbo
shading interp
title('3D Beam Pattern of Dipole Antenna');
xlabel('X');
ylabel('Y');
zlabel('Z');
% Function to calculate electric field using Pocklington's method
function [E_theta, E_phi] = calculate_pockington(theta, phi, lambda, d, N_directors, N_reflectors)
    % Constants
    k = 2*pi / lambda; % Wavenumber

    % Element currents (amplitudes are 1 for simplicity)
    I0 = 1; % Current amplitude
    I_director = 0.5; % Director current amplitude
    I_reflector = -0.5; % Reflector current amplitude
    
    % Driven element (dipole)
    E_theta_driven = cos(theta); % E-field in theta direction
    E_phi_driven = zeros(size(phi)); % E-field in phi direction
    
    % Directors
    for k_dir = 1:N_directors
        beta_dir = k * d * k_dir * cos(phi); % Phase shift for each director
        E_theta_dir = I_director * cos(beta_dir - theta); % E-field in theta direction
        E_phi_dir = -I_director * sin(beta_dir) * sin(theta); % E-field in phi direction
        E_theta_driven = E_theta_driven + E_theta_dir;
        E_phi_driven = E_phi_driven + E_phi_dir;
    end
    
    % Reflectors
    for k_ref = 1:N_reflectors
        beta_ref = k * d * k_ref * cos(phi); % Phase shift for each reflector
        E_theta_ref = I_reflector * cos(beta_ref + theta); % E-field in theta direction
        E_phi_ref = -I_reflector * sin(beta_ref) * sin(theta); % E-field in phi direction
        E_theta_driven = E_theta_driven + E_theta_ref;
        E_phi_driven = E_phi_driven + E_phi_ref;
    end
    
    % Total electric field components
    E_theta = E_theta_driven;
    E_phi = E_phi_driven;
end
