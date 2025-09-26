clear;
clear all.;
clc;
yagi_near_field_beam_pattern()
% % MATLAB Script to Calculate the Beam Pattern of a Yagi-Uda Antenna
% % Operating Frequency: 435 MHz
% % Using Datasheet Values for Element Lengths and Spacings
% % Theta: Elevation angle (0 to pi), Phi: Azimuth angle (0 to 2pi)
% % Beam pattern points at 90 degrees elevation (z-axis)
% % Includes 3D plot of the radiation pattern
% 
% clear;
% clc;
% 
% % Constants
% c = 3e8; % Speed of light in m/s
% f = 435e6; % Operating frequency in Hz
% lambda = c / f; % Wavelength in meters
% k = 2 * pi / lambda; % Wave number
% 
% % Conversion factor: inches to meters
% inches_to_meters = 0.0254;
% 
% % Yagi-Uda Antenna Parameters (From Datasheet)
% % Element lengths (converted from inches to meters)
% R1 = 13.687 * inches_to_meters;
% E1 = 13.625 * inches_to_meters;
% D1 = [12.625, 12.250, 11.937, 11.750, 11.531, 11.375] * inches_to_meters;
% 
% % Element spacings (converted from inches to meters)
% R1s = 2.562 * inches_to_meters;
% D2s = [2.438, 6.313, 8.562, 9.938, 9.75, 9.437] * inches_to_meters;
% 
% % Number of elements
% N = 8; % Reflector, Driven, and 6 Directors
% 
% % Positions of the elements along the z-axis
% z_positions = [R1s, 0, R1s + cumsum(D2s)];
% 
% % Element lengths array
% L_elements = [R1, E1, D1];
% I = @(z_positions, L_elements) sin(k * (L_elements / 2 - abs(z_positions))); % Current distribution function
% % Current distribution on the elements (only exciter is active)
% I_exciter = I; % Unit excitation
% I_parasitic = zeros(1, N);
% 
% 
% % Far-field calculation
% theta = linspace(0, 2*pi, 360);
% phi = linspace(0, pi, 360);
% [Theta, Phi] = meshgrid(theta, phi);
% E_theta = zeros(size(Theta));
% E_phi = zeros(size(Phi));
% 
% for n = 1:N
%     z_n = z_positions(n); % Position of the nth element
%     L_n = L_elements(n); % Length of the nth element
%     if n == 1
%         I_current = -0.5 * I_exciter(z_n, L_n);
%     elseif n==2
%         I_current = I_exciter(z_n, L_n);
%     else
%         I_parasitic(n) = 0.3 * I_exciter(z_n, L_n) * exp(1j * (pi/4));
%     end
%     for m = 1:length(theta)
%         for p = 1:length(phi)
%             x = sin(Theta(m, p)) * cos(Phi(m, p));
%             y = sin(Theta(m, p)) * sin(Phi(m, p));
%             z = cos(Theta(m, p));
%             r = sqrt(x^2 + y^2 + (z - z_n)^2) + eps;
%             E_theta(m, p) = E_theta(m, p) + I_current * exp(-1j * k * r) / (lambda * r);
%         end
%     end
% end
% 
% E_total = abs(E_theta);
% E_total = 10 * log10(E_total);
% 
% % Convert spherical to Cartesian coordinates for 3D plot
% X = sin(Theta) .* cos(Phi) .* E_total;
% Y = sin(Theta) .* sin(Phi) .* E_total;
% Z = cos(Theta) .* E_total;
% 
% % 3D Plot of the radiation pattern
% figure;
% surf(X, Y, Z, E_total, 'EdgeColor', 'none');
% colormap(jet);
% colorbar;
% xlabel('X'); ylabel('Y'); zlabel('Z');
% title('3D Radiation Pattern of Yagi-Uda Antenna');
% axis equal;
% view(45, 30);
% 
% % Polar plot of the radiation pattern
% figure;
% polarplot(theta + pi/2, E_total(1, :));
% title('Polar Radiation Pattern of Yagi-Uda Antenna (Azimuth Plane)');
% 
