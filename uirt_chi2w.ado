*uirt_chi2w.ado 
*ver 1.1
*2026.12.22
*everythingthatcounts@gmail.com

cap m: mata drop  _display_matrix_as_table()

capture prog drop uirt_chi2w
program define uirt_chi2w, rclass
version 10
syntax [varlist] [, bins(numlist integer max=1 >=1) NPQmin(numlist max=1 >0) NPQReport] 
	
	if("`e(cmd)'" != "uirt"){
		error 301
	}
	else{
	
		local args `"`0'"'
		if inlist(substr(strtrim(`"`args'"'),1,1),"",",") local args `"*`args'"'
		local postest `"chi2w(`args')"'
		
		unab allvars: *
		if("`allvars'"=="`varlist'"){
			local varlist=""
		}
		
		cap mat l  e(item_fit_chi2W)
		local if_chi2w= _rc==0
		
		if("`varlist'"=="" & "`bins'"=="" & "`npqmin'"=="" & "`npqreport'"=="" & `if_chi2w'){
			m: st_local("if_min_npq",strofreal(sum(st_matrixcolstripe("e(item_fit_chi2W)"):=="min_npq")))
			if(`if_min_npq'){
				m: decimals=(3,4,0,0,1)
			}
			else{
				m: decimals=(3,4,0,0)
			}
			
			mat temp=e(item_fit_chi2W)			
		}
		else{
			if("`npqreport'"!=""){
				m: decimals=(3,4,0,0,1)
			}
			else{
				m: decimals=(3,4,0,0)
			}
			
			tempname backup
			quietly estimates store `backup'
			capture noisily {
				`e(cmdstrip)' `postest' fix(prev used) err(stored) nit(0) tr(0) not noh
				mat temp=e(item_fit_chi2W)
			}
			local errcode = _rc
			quietly estimates restore `backup'
			quietly estimates drop `backup'
			if `errcode' exit `errcode'
			
		}
		
		local ncol_temp=colsof(temp)
		if(`ncol_temp'>1){
			m: _display_matrix_as_table("temp",decimals)
			return matrix item_fit_chi2W temp 
		}
	}
	
end


mata
	void _display_matrix_as_table(string scalar matname, real matrix decimals){
		
		matrix_rown=st_matrixrowstripe(matname)[.,2]
		matrix_coln=st_matrixcolstripe(matname)[.,2]
		matrix_vals=st_matrix(matname)
		
		col_len=13
		n_col=cols(matrix_vals)
		
		printf("{txt}{hline "+strofreal(col_len)+"}{c TT}{hline "+strofreal(n_col*col_len)+"}\n")
		
		temp_line="{txt}{space 13}{c |}"
		for(c=1;c<=n_col;c++){
			temp_line=temp_line+" "*(13-strlen(matrix_coln[c]))+matrix_coln[c]
		}
		temp_line=temp_line+"\n"
		printf(temp_line)
		
		printf("{txt}{hline "+strofreal(col_len)+"}{c +}{hline "+strofreal(n_col*col_len)+"}\n")
	
		for(r=1;r<=rows(matrix_vals);r++){
			temp_line="{txt}"+matrix_rown[r]+" "*(13-strlen(matrix_rown[r]))+"{c |}"
			for(c=1;c<=cols(matrix_vals);c++){
				temp_val=strofreal(matrix_vals[r,c],"%9."+strofreal(decimals[c])+"f")
				temp_line=temp_line+"{res}"+" "*(13-strlen(temp_val))+temp_val
			}
			temp_line=temp_line+"\n"
			printf(temp_line)
		}
		
		printf("{txt}{hline "+strofreal(col_len)+"}{c BT}{hline "+strofreal(n_col*col_len)+"}\n")
		
	}
end
