%FDTD simulation
param;

%waveform
u=20*dz; %width
lambda=20*dz; %wavelength
kl=2*pi/lambda;

T=(N-1)*dt;
t=linspace(0,T,N);
tc=T/8;

zi=v*(t-tc);
source=exp(-(zi/u).^2);

figure(1)

for n=1:N
    plot(z,E)
    axis([Zmin Zmax Emin Emax])
    
    E(1)=source(n);

    E(2:K)=E(2:K)-diff(H)*b;

    E(K)=0;

    H(1:K-1)=H(1:K-1)-diff(E)*a;


    pause(tau)
   
end


