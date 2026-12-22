*uirt_icc.ado 
*ver 1.2
*2026.12.22
*everythingthatcounts@gmail.com

capture prog drop uirt_icc
program define uirt_icc
version 10
syntax [varlist] [, bins(numlist integer max=1 >=1) Format(str) CLeargraphs NOObs pv pvbin(numlist max=1 >=100 <=100000) Colors(str) tw(str asis) PREFix(str) SUFfix(str)] 
	
	if("`e(cmd)'" != "uirt"){
		error 301
	}
	else{
	
		local args `"`0'"'
		if inlist(substr(strtrim(`"`args'"'),1,1),"",",") local args `"*`args'"'
		local postest `"icc(`args')"'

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

