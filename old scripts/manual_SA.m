function [SideLobe,V,elempos] = manual_SA(E,a,b,int,Az,El,fc)

data_pseudoarray;
% yagi;
%r = a + (b-a).*rand(N,1)

for i=1:int
    
        elempos(:,:,i)=[E(1,:)+a+(b-a)*rand(1,20);...
            E(2,:)+a+(b-a)*rand(1,20);E(3,:)];
            arbitrary = phased.ConformalArray(...
            'ElementPosition', elempos(:,:,i),...
            'ElementNormal', [0;90] ,...
            'Element',ant);
            V(:,:,i)=pattern(arbitrary,fc,Az,El,'PropagationSpeed',c, ...
            'CoordinateSystem','polar','Type','directivity');
            for j=1:length(Az)
            [SideLobe(j,i),ind(j,i)]= findpeaks(V(:,j,i),'NPeaks',1,'SortStr','descend');
            bw(j,i)=(90-abs(El(ind(j,i))))*2;
            MainLobe(j,i) = max(V(:,j,i));
            end
            i=i+1    
end
figure
for i=1:int
subplot(211)
hold on
plot(Az,abs(bw(:,i)),'-o','MarkerSize',3)
xlim([min(Az) max(Az)])
title('Full Az Scan of Elevation Cut Side Lobe BW')
xlabel('Azimuthal Angle')
ylabel('Beamwidth [degrees]')
grid
hold off
end
for i=1:int
subplot(212)
hold on
plot(Az,SideLobe(:,i));
plot(Az,MainLobe(:,i),'r');
ylabel('Magnitude [dB]')
ylim([10 30])
xlim([min(Az) max(Az)])

title('Full Az Scan of Elevation Cut Side Lobe Level')
xlabel('Azimuthal Angle')
grid
hold off

end
% figure
% for i=1:int
% hold on
% plot(Az,SideLobe(:,i));
% 
% end
% grid
% title('Full Azimithal Scan of Elevation Cut Side Lobe Distribution')
% xlabel('Azimuthal Angle')
% ylabel('Magnitude')
% hold off

end