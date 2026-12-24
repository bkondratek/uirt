*uirt_esf.ado 
*ver 1.1
*2026.12.22
*everythingthatcounts@gmail.com

capture prog drop uirt_esf
program define uirt_esf
version 10
syntax [varlist] [, bins(numlist integer max=1 >=1) Format(str) CLeargraphs NOObs Color(str) tw(str asis) PREFix(str) SUFfix(str) all tesf] 
	
	if("`e(cmd)'" != "uirt"){
		error 301
	}
	else{
	
		local args `"`0'"'
		if inlist(substr(strtrim(`"`args'"'),1,1),"",",") local args `"*`args'"'
		local postest `"esf(`args')"'

		tempname backup
		quietly estimates store `backup'
		capture noisily {
			`e(cmdstrip)' `postest' fix(prev used) err(stored) nit(0) tr(0) not noh
		}
		local errcode = _rc
		quietly estimates restore `backup'
		quietly estimates drop `backup'
		if `errcode' exit `errcode'
	
	}
	
end

