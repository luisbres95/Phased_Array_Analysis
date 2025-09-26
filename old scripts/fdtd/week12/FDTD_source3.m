%FDTD simulation
param;

%waveform
u=20*dt; %width
period=20*dt; %wavelength
w=2*pi/period;

T=(N-1)*dt;
t=linspace(0,T,N);
tc=4*u;
ti=t-tc;

ks=100;
source=exp(-(ti/u).^2).*cos(w*ti);

figure(1)

for n=1:N
    plot(z,E)
    axis([Zmin Zmax Emin Emax])
    
    E(ks)=E(ks)+source(n);
    

    H(1:K-1)=H(1:K-1)-diff(E)*a;
    H(K)=H(K)-(0-E(K))*a;

    E(2:K)=E(2:K)-diff(H)*b;
    E(3*ks)=0;

    

    pause(tau)
   
end


