% this code uses the source of E-field located at k=ks
% waveform propagates to the LEFT
param; % parameter file
% waveform parameters
U = 20 * dt; % width
period = 20 * dt; % period
w = 2*pi/period;
% source waveform
T = (N-1) * dt; % total duration of simulation
tc = 4 * U; % time for peak
t = linspace(0, T, N) - tc; % time vector (needed for source)
source = exp(-(t/U).^2) .* cos(w*t);
ks = 100; %1 % location of the source for "E" field
% time-domain simulation
figure(1)
for n = 1:N

 plot(z, E)
 axis([Zmin Zmax Emin Emax])

 E(ks) = source(n);
 H(ks) = -a * E(ks);

 H = H - [diff(E), 0] * a;

 E = E - [0, diff(H)] * b;

 E(K) = 0;

 pause(tau)

end