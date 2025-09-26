% Define the gain patterns of the Yagi antennas as functions of azimuth and elevation angles
% For example, you can define them using matrices representing the gain values at different angles
clear;
clc;
clear all.;
% Define frequency range
freq_range = linspace(100e6, 1e9, 100); % Adjust frequency range as needed

% Constants
c = 3e8; % Speed of light (m/s)
lambda = c./freq_range; % Wavelength

% Antenna parameters
dipole_length = 0.5*lambda; % Length of each dipole element
director_spacing = 0.25*lambda; % Spacing between directors
num_directors = 5; % Number of directors

% Calculate effective length of the dipole
eff_length = dipole_length + 0.478.*director_spacing.*num_directors;

% Calculate free space path loss
FSPL = 20*log10(4*pi*eff_length./lambda);

% Assuming both antennas are identical, calculate transmission coefficient
transmission_coefficient = 1 ./ (10.^(FSPL./20));

% Plot
figure;
plot(freq_range/1e6, transmission_coefficient);
xlabel('Frequency (MHz)');
ylabel('Transmission Coefficient');
title('Transmission Coefficient vs. Frequency for Yagi Antennas');
grid on;


