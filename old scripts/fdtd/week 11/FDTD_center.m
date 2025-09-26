%FDTD simulation
param;

%waveform
u=20*dz; %width
lambda=20*dz; %wavelength
kl=2*pi/lambda;

E=exp(-(z/u).^2).*cos(kl*z);
%counter-propagating in both directions simultaneously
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
    % E(1)=E(1)-(H(1)-H(K))*b; %K=1

    %Second stage E
    for k=2:K
        E(k)=E(k)-(H(k)-H(k-1))*b;
    end
    %Electric periodic boundary conditions
    E(1)=E(1)-(H(1)-H(K))*b; %K=1
    pause(tau)
   
end


