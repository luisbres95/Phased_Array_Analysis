%FDTD simulation
param;

%waveform
u=20*dz; %width
lambda=20*dz; %wavelength
kl=2*pi/lambda;
cos=cos(kl*z);
E=exp(-(z/u).^2);
H=-E*a;
figure(1)

for n=1:N
    plot(z,E)
    axis([Zmin Zmax Emin Emax])
    
    %Left propagation, first stage H
    
    for k=1:K-1
        H(k)=H(k)-(E(k+1)-E(k))*a;
    end
    
    %Magnetic periodic boundary conditions
    H(K)=H(K)-(E(1)-E(K))*a; %K=k
    E(1)=0;
    %Second stage E
    for k=2:K
        E(k)=E(k)-(H(k)-H(k-1))*b;
    end
    %Electric periodic boundary conditions
    E(K)=0; %K=1
    pause(tau)
   
end


