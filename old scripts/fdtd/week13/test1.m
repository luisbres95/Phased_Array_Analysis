% 2-d simulation M-script with all for-loops shown explicitly
clear;
clc;
clear all.;
param;
% source waveform
t = 0:(N-1); % time vector (needed for source)
u = 10; % width
tc = 40; % time for peak
source = exp(-(t-tc).^2/u^2); % Gaussian envelop
is = 40; % location of the source for "E" field
js = 60;
figure(1)
for n = 1:N

 Ez(is, js) = Ez(is, js) + source(n); % source at i=is, j=js
 % update of "Hx"
 for i = 1:I
     for j = 1:J-1
        Hx(i,j) = Hx(i,j) - (Ez(i,j+1) - Ez(i,j)) * b;
     end
     Hx(i,J) = Hx(i,J) - (0 - Ez(i,J)) * b;
 end

 % update of "Hy"
 for j = 1:J
     for i = 1:I-1
        Hy(i,j) = Hy(i,j) + (Ez(i+1,j) - Ez(i,j)) * a;
     end
     Hy(I,j) = Hy(I,j) + (0 - Ez(I,j)) * a;
 end
 % udate of "Ez"
 Ez(1,1) = Ez(1,1) + (Hy(1,1) - 0) * a ...
 - (Hx(1,1) - 0) * b;
 for j = 2:J
     Ez(1,j) = Ez(1,j) + (Hy(1,j) - 0) * a ...
     - (Hx(1,j) - Hx(1,j-1)) * b;
 end

 for i = 2:I
    Ez(i,1) = Ez(i,1) + (Hy(i,1) - Hy(i-1,1)) * a ...
    - (Hx(i,1) - 0) * b;
     for j = 2:J
         Ez(i,j) = Ez(i,j) + (Hy(i,j) - Hy(i-1,j)) * a ...
         - (Hx(i,j) - Hx(i,j-1)) * b;
     end
 end

 pcolor(Ez)
 shading flat
 colorbar
 colormap([0 0 0; jet]);
 axis equal tight
 title(['time is ' num2str(n) ' out of ' num2str(N)])
 drawnow;
% plot(Ez(:,js))
% title(['time is ' num2str(n) ' out of ' num2str(N)])
% pause(tau)

end