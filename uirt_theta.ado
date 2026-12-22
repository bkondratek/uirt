*uirt_theta.ado 
*ver 1.3
*2026.12.22
*everythingthatcounts@gmail.com

capture prog drop uirt_theta
program define uirt_theta, rclass
version 10
syntax [namelist] [, eap nip(numlist integer max=1 >=2 <=195) pv(numlist integer max=1 >=0) pvreg(str) SUFfix(namelist max=1) SCale(numlist max=2 min=2) SKIPNote]  
	
	if("`e(cmd)'" != "uirt"){
		error 301
	}
	else{
	
		if("`0'"==""){
			local postest="theta(, eap)"
		}
		else{
			local postest="theta(`0')"	
		}
	
		tempname backup
		quietly estimates store `backup'
		capture noisily {
			`e(cmdstrip)' `postest' fix(prev used) err(stored) nit(0) tr(0) not noh
			if strlen("`pvreg'") {
				mat temp=e(pvreg_b_hist)
			}
		}
		local errcode = _rc
		quietly estimates restore `backup'
		quietly estimates drop `backup'
		if `errcode' exit `errcode'

		if strlen("`pvreg'") {
			return matrix pvreg_b_hist temp
		}
	
	}
	
end

