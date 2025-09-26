% same as "test1_reflB.m" but without for-loops in "k"
% reflective boundary conditions
%Direction-right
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

 E(1) = 0;

 E(2:K) = E(2:K) - diff(H) * b;

 E(K) = 0;

 H(1:K-1) = H(1:K-1) - diff(E) * a;
 pause(tau)

end