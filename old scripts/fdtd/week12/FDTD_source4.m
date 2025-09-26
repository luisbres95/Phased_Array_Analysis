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


h1=0;
h2=0;
e1=0;
e2=0;

figure(1)

for n=1:N
    plot(z,E)
    axis([Zmin Zmax Emin Emax])
    
    E(ks)=E(ks)+source(n);
    
    %update H using E
    H(1:K-1)=H(1:K-1)-diff(E)*a;

    H(K)=H(K)-(e2-E(K))*a;

    %record H at the boundary
    h2=h1;
    h1=H(1);

    %update E using H
    E(1)=E(1)-(H(1)-h2)*b;
    E(2:K)=E(2:K)-diff(H)*b;

    e2=e1;
    e1=E(K);
   

    

    pause(tau)
   
end


