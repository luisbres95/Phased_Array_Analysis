% Parameters
N = 20;              % Number of elements in the array
d = 0.5;            % Element spacing in meters
lambda = 0.1;       % Wavelength in meters
c = 3e8;            % Speed of light in m/s
theta = 30;         % Elevation angle in degrees
phi = 45;           % Azimuthal angle in degrees

% Time vector
t = 0:0.001:1;       % Time vector from 0 to 1 seconds with 1 ms step

% Incoming signal (example: a sinusoidal signal)
f = 10;           % Frequency of the incoming signal in Hz
x = cos(2*pi*f*t);   % Incoming signal

% Compute phased delays
phased_delays = 2 * pi * (d / lambda) * (sin(deg2rad(theta)) * cos(deg2rad(phi)) + sin(deg2rad(phi)) * cos(deg2rad(theta)));
time_delay=d * (sin(deg2rad(theta)) * cos(deg2rad(phi)) + sin(deg2rad(phi)) * cos(deg2rad(theta))) / c;
% Generate wavefront signals for each element
wavefront_signals = zeros(N, length(t));
for n = 1:N
    
    wavefront_signals(n, :) = cos(2*pi*f*t - n * phased_delays);
    
end

% Compute aggregated beamformed signal
beamformed_signal = sum(wavefront_signals);

% Plot the results
figure;

subplot(2, 1, 1);
plot(t, x);
title('Incoming Signal');

subplot(2, 1, 2);
plot(t, real(beamformed_signal));
title('Real Part of Beamformed Signal');

% subplot(3, 1, 3);
% plot(t, imag(beamformed_signal));
% title('Imaginary Part of Beamformed Signal');
% xlabel('Time (s)');
