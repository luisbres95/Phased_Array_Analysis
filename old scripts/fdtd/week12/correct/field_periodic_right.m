% same as "test1_periodicB.m" but without for-loops in "k"
% direction = RIGHT
param;
% waveform
u = 20*dz; % width
lambda = 20*dz; % wavelength
kl = 2*pi/lambda;
E = exp(-(z/u).^2) .* cos(kl*z);
H = E * a;
% time-domain simulation
figure(1)
for n = 1:N

 plot(z, E)
 axis([Zmin Zmax Emin Emax])

 E = E - [H(1)-H(K), diff(H)] * b;

 H = H - [diff(E), E(1)-E(K)] * a;

 pause(tau)

end