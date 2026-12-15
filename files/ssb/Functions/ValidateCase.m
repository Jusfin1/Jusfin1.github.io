function errorMsg = ValidateCase(cn,tb,b1,d1,E,L,w,ms)

% cn = Case number (Column 1)
% tb = Type of beam / cross-section shape, 1-5 (Column 2)
% b1 = Outer base / width in inches (Column 3)
% d1 = Outer diameter / height in inches (Column 4)
% E  = Young's modulus in psi (Column 5)
% L  = Length of the beam in inches (Column 6)
% w  = Loading in lb/in or lb (Column 7)
% ms = Maximum allowed stress in psi (Column 8)

errorMsg = '';

% Check for missing or invalid numerical data
if any(~isfinite([cn,tb,b1,d1,E,L,w,ms]))
    errorMsg = 'Missing or invalid numerical data.';
elseif cn <= 0 || cn ~= floor(cn)
    errorMsg = 'Case number must be a positive whole number.';
elseif tb ~= 1 && tb ~= 2 && tb ~= 3 && tb ~= 4 && tb ~= 5
    errorMsg = 'Beam type (Must be 1 to 5).';
elseif E <= 0
    errorMsg = 'Young''s Modulus must be positive.';
elseif L <= 0 
    errorMsg = 'Length must be positive.';
elseif d1 <= 0 
    errorMsg = 'Outer diameter/height must be positive.';
elseif b1 <= 0 && (tb == 1 || tb == 2 || tb == 5)
    errorMsg = 'Outer base/width must be positive.';
elseif w <= 0
    errorMsg = 'Loading must be positive.';
elseif ms <= 0
    errorMsg = 'Maximum allowed stress must be positive.';
end
