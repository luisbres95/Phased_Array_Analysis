% The boundaries are excluded from the update equations.
% The fields at the boundaries stay constant (=initiated to zero)
clear;
clc;
clear all.;
param;
% source waveform
t = 0:(N-1); % time vector (needed for source)
u = 10; % width
tc = 40; % time for peak
source = exp(-(t-tc).^2/u^2); % Gaussian envelop
is = 80; % location of the source for "E" field
js = 60;
it = 10; % initial location of the target
jt = 120;
v = 0.4; % velocity of the target
figure(1)
for n = 1:N

 Ez(is, js) = Ez(is, js) + source(n); % source at i=is, j=js
 Ez(it + floor(v*(n-1)), jt) = 0; % moving target
 for i = 1:I-1
 for j = 1:J-1
 Hx(i,j) = Hx(i,j) - (Ez(i,j+1) - Ez(i,j)) * b;
 Hy(i,j) = Hy(i,j) + (Ez(i+1,j) - Ez(i,j)) * a;
 end
 end

 for i = 2:I-1
 for j = 2:J-1
 Ez(i,j) = Ez(i,j) + (Hy(i,j) - Hy(i-1,j)) * a ...
 - (Hx(i,j) - Hx(i,j-1)) * b;
 end
 end

 pcolor(Ez)
 shading flat
 colorbar
 colormap([0 0 0; jet]);
 caxis([-0.05 0.05])
 axis equal tight
 title(['time is ' num2str(n) ' out of ' num2str(N)])
 drawnow
% plot(Ez(:,js))
% pause(tau)
end