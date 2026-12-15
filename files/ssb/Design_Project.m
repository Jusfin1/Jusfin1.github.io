% Simply Supported Beam Design Project
% ENGR 1181
% This program reads beam data from an Excel file,
% calculates displacement, shear stress, and bending moment,
% determines whether each beam is predicted to break,
% and displays graphs and saves results to a text file.
clc;clear;
addpath('Functions');
datafile=input("Insert excel file name: ","s");

% Check if the Excel file exists
while ~isfile(datafile +'.xlsx')
    disp('File not found. Please try again.');
    datafile=input("Insert excel file name: ",'s');
end

data=readmatrix(datafile+".xlsx");
% Check the number of columns in the Excel file
if size(data,2) ~= 8
    error('Excel file must contain 8 columns.');
end
casesPerFigure=input('Enter the number of cases per figure: ');

while casesPerFigure <= 0 || casesPerFigure ~= floor(casesPerFigure)
    disp('Enter a positive whole number.');
    casesPerFigure=input('Enter the number of cases per figure: ');
end

plotCount=0;
% Create output text file
fid=fopen('BeamResults.txt','w');
if fid == -1
    error('Unable to create output file.');
end

fprintf(fid,'Simply Supported Beam Analysis Results\n\n');
fprintf(fid,'Units: E (psi), I (in^4), Load (lb/in or lb), L (in)\n');
fprintf(fid,'Displacement (in), Shear (lb), Moment (lb-in), Stress (psi)\n\n');
% Process each beam case
for k=1:size(data,1)
    Case=data(k,:);
    Number=Case(:,1);
    fprintf('\nCase Number: %d\n',Number);
% Extract beam properties from Excel data
type=Case(:,2);
base=Case(:,3);
diahei=Case(:,4);
Young=Case(:,5);
Meter=Case(:,6);
Loading=Case(:,7);
maxstress=Case(:,8);
errorMsg=ValidateCase(Number,type,base,diahei,Young,Meter,Loading,maxstress);

if ~isempty(errorMsg)
    fprintf('Error: %s\n',errorMsg);
    fprintf(fid,'Case %d - Error: %s\n',Number,errorMsg);
    continue;
end
% Obtain inner dimensions for hollow beams
interbase=0;
interdiahei=0;
if type == 2
    while true
    interbase=input('Enter the Inner base: ');
    if interbase >0 && interbase < base
        break;
    end
    disp('Invalid inner base.');
end
   while true
    interdiahei=input('Enter the Inner height or diameter: ');
    if interdiahei > 0 && interdiahei < diahei
        break;
    end
    disp('Invalid inner height.');   
end
end

if type == 4
    while true
        interdiahei=input('Enter the Inner diameter: ');
        if interdiahei > 0 && interdiahei < diahei
            break;
        end
        disp('Invalid inner diameter.');
    end
end
% Calculate moment of inertia and cross-sectional area
[Inertia, A]=calcSectionProps(type,base,diahei,interbase,interdiahei);
% Obtain position increment from user
increment=input('Enter the position increment (in): ');

while isempty(increment) || increment <= 0 || increment > Meter
    disp('Invalid position increment.');
    increment=input('Enter the position increment (in): ');
end

x=0:increment:Meter;

if x(end) ~= Meter
    x=[x Meter];
end
disp('1. Uniformly Distributed Load');
disp('2. Point Load at Center');
disp('3. Point Load at Any Location');
% Select loading condition
Location=input('Select a loading condition (1-3): ');

while Location ~= 1 && Location ~= 2 && Location ~= 3
    disp('Invalid loading condition.');
    Location=input('Select a loading condition (1-3): ');
end
a_ratio=0;
if Location == 3
    a_ratio=input('Enter the point load location ratio (0 to 1): ');

   while a_ratio <= 0 || a_ratio >= 1
    disp('Point load ratio must be between 0 and 1, excluding endpoints.');
    a_ratio=input('Enter the point load location ratio (0 to 1): ');
end
end
if Location == 1 || Location == 2
    x=sort(unique([x Meter/2]));
elseif Location == 3
    a=a_ratio*Meter;
    b=Meter-a;

    if a <= b
        xmax=Meter-sqrt((Meter^2-a^2)/3);
    else
        xmax=sqrt((Meter^2-b^2)/3);
    end

    x=sort(unique([x a xmax]));
end
% Calculate beam response
[y,V,M]=calcBeamResponse(Location,x,Loading,Meter,Young,Inertia,a_ratio);
% Determine maximum values and their locations
[Vmax,Vindex]=max(abs(V));
[Mmax,Mindex]=max(abs(M));
[ymax,yindex]=max(abs(y));

Vlocation=x(Vindex);
Mlocation=x(Mindex);
ylocation=x(yindex);
shearstr=Vmax/A;
shearStress=V/A;
% Check for unrealistic displacement
unrealistic=false;

if ymax > 0.1*Meter
    unrealistic=true;
    fprintf('Warning: Unrealistic beam displacement.\n');
end
fprintf('Moment of Inertia: %.4f in^4\n',Inertia);
fprintf('Maximum Displacement: %.4f in at x = %.4f in\n',ymax,ylocation);
fprintf('Maximum Shear Force: %.4f lb at x = %.4f in\n',Vmax,Vlocation);
fprintf('Maximum Bending Moment: %.4f lb-in at x = %.4f in\n',Mmax,Mlocation);
fprintf('Maximum Shear Stress: %.4f psi at x = %.4f in\n',shearstr,Vlocation);
% Determine whether the beam is predicted to break
if shearstr > maxstress
    fprintf('Beam will break\n');
    failure='Yes';
else 
    fprintf('Beam will not break\n');
    failure='No';
end
% Identify the loading condition
if Location == 1
    loadName='UDL';
elseif Location == 2
    loadName='Center Point';
else
    loadName='Off-Center Point';
end
% Write calculated results to output file
fprintf(fid,'Case %d (%s): E=%.4g, I=%.4g, Load=%.4g, L=%.4g, Displacement=%.4g, Shear=%.4g, Moment=%.4g, Stress=%.4g, Break=%s\n',Number,loadName,Young,Inertia,Loading,Meter,ymax,Vmax,Mmax,shearstr,failure);
if unrealistic
    fprintf(fid,'Warning: Unrealistic beam displacement.\n');
end
% Plot valid beam cases in groups
if ~unrealistic
    if mod(plotCount,casesPerFigure)==0
        figure;
    end

    plotCount=plotCount+1;
    markers={'o','s','^','d','x','+'};
    marker=markers{mod(plotCount-1,6)+1};

    subplot(3,1,1);
    hold on;
plot(x,y,marker,'DisplayName',sprintf('Case %d',Number));
legend('show');
    xlabel('Position (in)');
    ylabel('Displacement (in)');
    title('Beam Displacement');
    grid on;

    subplot(3,1,2);
    hold on;
plot(x,shearStress,marker,'DisplayName',sprintf('Case %d',Number));
legend('show');
    xlabel('Position (in)');
    ylabel('Shear Stress (psi)');
    title('Beam Shear Stress');
    grid on;

    subplot(3,1,3);
    hold on;
plot(x,M,marker,'DisplayName',sprintf('Case %d',Number));
legend('show');
    xlabel('Position (in)');
    ylabel('Bending Moment (lb-in)');
    title('Beam Bending Moment');
    grid on;
end
end
% Close output text file
fclose(fid);
disp('Results saved to BeamResults.txt');