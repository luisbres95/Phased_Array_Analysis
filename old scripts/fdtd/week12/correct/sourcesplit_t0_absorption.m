% same as "test6.m" but with PML boundary conditions at k=1 and k=K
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
ks = 100; % location of the source for "E" field
% ks = 2; % works but ks = 1 does not work
% temporary storage variables: e1, e2, h1, h2
e1 = 0;
e2 = 0;
h1 = 0;
h2 = 0;
% time-domain simulation
figure(1)
for n = 1:N

 plot(z, E)
 axis([1.2*Zmin 1.2*Zmax Emin Emax])
 title(["simulation time n = ", num2str(n)])

 E(ks) = E(ks) + source(n); % source at k=ks

 % update "H" using "E"
 H = H - [diff(E), e2 - E(K)] * a;

 % record "H" at the boundary
 h2 = h1;
 h1 = H(1);
 % update "E" using "H"
 E = E - [H(1) - h2, diff(H)] * b;

 % record "E" at the boundary
 e2 = e1;
 e1 = E(K);

 pause(tau)

end