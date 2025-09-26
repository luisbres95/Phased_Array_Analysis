%FDTD simulation
param;

%waveform
u=20*dz; %width
lambda=20*dz; %wavelength
kl=2*pi/lambda;

E=exp(-(z/u).^2).*cos(kl*z);
H=-E*a;
figure(1)

for n=1:N
    plot(z,E)
    axis([Zmin Zmax Emin Emax])
    
    %Left propagation, first stage H
     

    H=H-[diff(E),E(1)-E(K)]*a;

    E=E-[H(1)-H(K),diff(H)]*b;

    E(1)=0;
    E(K)=0; %K=1
    pause(tau)
   
end


