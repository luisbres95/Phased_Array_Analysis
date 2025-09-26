clear; clc; clear all.
max_time = 600;
Ex=zeros(1,200);
Hy=zeros(1,200);
IE=zeros(1,max_time);
mu0=4*pi*10^-7;
dx=0.0377;
dt=dx/(6e8);
f=2*10^9;
w=2*pi*f;
e0=8.854e-12;
mr=1;
er=ones(1,200);
er(80:120)=4;
alpha1=dt./(e0*er*dx);
alpha2=dt./(mu0*mr*dx);
%ABC
E_low_m2=0;
E_low_m1=0;
E_high_m2=0;
E_high_m1=0;
spread=25;
t0=150;
T=0;
for n=1:max_time
 T=T+1;
 for k=2:200
 
 Ex(k)=Ex(k)+(dt/(e0*er(k)*dx))*(Hy(k-1)-Hy(k));
 
 pulse=cos(w.*T).*exp(-1.*((t0-T)./spread)^2)/50;
 Ex(5)=Ex(5)+pulse;
 Ex(k)=Ex(k)+alpha1(k).*(Hy(k-1)-Hy(k));
 end

% Boundary Condition
 Ex(1) =E_low_m2;
 E_low_m2=E_low_m1;
 E_low_m1=Ex(2);
 Ex(200)=E_high_m2;
 E_high_m2 = E_high_m1;
 E_high_m1 = Ex(200 - 1);
for j=1:200-1
 Hy(j)=Hy(j)+alpha2*(Ex(j)-Ex(j+1));
end
 % for j=1:200-1
 % if(j >=50 && j <=90)
 % mr=1;
 % else
 % Hy(j)=Hy(j);
 % end
 % end
 figure(1)
 plot(Ex,'r','LineWidth',2);
 rectangle('Position',[80,-1.5,40,3],'LineWidth',2,'LineStyle','--')
 grid on
 xlabel('Space Coordinates');
 ylabel('E-field\it{(V/m)}');
 axis([0 200 -5 5])
 title(['Time = ',num2str(n)]);
 pause(0.05)
 end 