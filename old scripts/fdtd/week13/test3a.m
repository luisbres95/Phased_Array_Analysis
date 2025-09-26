% The boundaries are excluded from the update equations.
% The fields at the boundaries stay constant (=initiated to zero)
clear;
clc;
clear all.;
%parameters
N = 400; % size of t-vector
I = 200; % size of x-vector
J = 300; % size of y-vector
% field initiation
Ez = zeros(I,J);
Hx = zeros(I,J);
Hy = zeros(I,J);
% simulation parameters
a = 1/sqrt(2);
b = a;
tau = 0.1; % pause time (for plotting) 
% source waveform
t = 0:(N-1); % time vector (needed for source)
u = 10; % width
tc = 40; % time for peak
source = exp(-(t-tc).^2/u^2); % Gaussian envelop
is = 80; % location of the source for "E" field
js = 60;
it = 100:1:120; % location of the target
jt = 100:1:120;
figure(1)
for n = 1:N

 Ez(is, js) = Ez(is, js) + source(n); % source at i=is, j=js
 Ez(it, jt) = 0; % target at i=it, j=jt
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
 drawnow;
% plot(Ez(:,js))
% pause(tau)
end