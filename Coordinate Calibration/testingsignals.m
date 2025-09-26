% %Testing signals
% Fs = 1000;                    % Sampling frequency
% T = 1/Fs;                     % Sampling period
% L = 1000;                     % Length of signal
% t = (0:L-1)*T;                % Time vector
% 
% fc=50;
% phi=pi/2;
% x1 = cos(2*pi*fc*t);          % First row wave
% x2 = cos(2*pi*fc*t+phi);         % Second row wave
% x3 = cos(2*pi*fc*t+2*phi);         % Third row wave
% 
% X = [x1; x2; x3];
% figure(1)
% for i = 1:3
%     hold on
%     plot(t(1:100),X(i,1:100))
%     title('Time Domain Signals')
%     legend({'Source','1 offset','2 offset'})
%     hold off
% end
% 
% dim = 2;
% 
% Y = fft(X,L,dim);
% 
% P2 = abs(Y/L);
% P1 = P2(:,1:L/2+1);
% P1(:,2:end-1) = 2*P1(:,2:end-1);
% 
% figure(2)
% for i=1:3
%     subplot(3,1,i)
%     plot(0:(Fs/L):(Fs/2-Fs/L),P1(i,1:L/2))
%     title("Row " + num2str(i) + " in the Frequency Domain")
% end



Fs = 100;
t = 0:1/Fs:1-1/Fs;
x = cos(2*pi*15*t - pi/4) + cos(2*pi*15*t + pi/2);


y = fft(x);
z = fftshift(y);

ly = length(y);
f = (-ly/2:ly/2-1)/ly*Fs;
figure(1)
subplot(2,1,1)
stem(f,abs(z))
xlim([0 50])
title("Double-Sided Amplitude Spectrum of x(t)")
xlabel("Frequency (Hz)")
ylabel("|y|")
grid



tol = 1e-6;
z(abs(z) < tol) = 0;

theta = angle(z);
subplot(2,1,2)
stem(f,theta/pi)
title("Phase Spectrum of x(t)")
xlabel("Frequency (Hz)")
ylabel("Phase/\pi")
xlim([0 50])
grid











