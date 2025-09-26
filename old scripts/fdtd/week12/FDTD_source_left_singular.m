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

ks=200;
source=exp(-(ti/u).^2).*cos(w*ti);

figure(1)

for n=1:N
    plot(z,E)
    axis([Zmin Zmax Emin Emax])
    
    E(ks)=source(n);
    H(ks)=-a*E(ks);
    H(1:K-1)=H(1:K-1)-diff(E)*a;
    H(K)=H(K)-(0-E(K))*a;

    E(2:K)=E(2:K)-diff(H)*b;
    E(K)=0;

   
    pause(tau)
   
end


