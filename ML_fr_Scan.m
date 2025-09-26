function k = ML_fr_Scan(freq,Az,El,array)

c = physconst ('LightSpeed');

for i=1:length(freq)
      

    V(:,:,i)=pattern(array,freq(i),Az,El,'PropagationSpeed',c, ...
    'CoordinateSystem','polar','Type','directivity');
    
%     MainLobe(i) = max(V(:,19,i));
    MainLobe(i)=max(max(V(:,:,i)));
    i=i+1

    
end


plot(freq/1e6,MainLobe,'LineWidth',1);
grid

xlabel('Frequency [MHz]')
ylabel('Amplitude [dBi]')
% ylim([0 35])
% xticks(freq)
% for i=1:length(MainLobe)
%     xtips1 = M(1).XEndPoints(i);
%     ytips1 = M(1).YEndPoints(i);
%     labels1 ="  "+MainLobe(i);
%     h1=text(xtips1,ytips1,labels1,'HorizontalAlignment','left',...
%         'VerticalAlignment','middle');
%     set(h1,'Rotation',90);
% end
% 
% end