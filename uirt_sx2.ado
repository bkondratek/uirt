*uirt_sx2.ado 
*ver 2.0
*2025.04.07
*everythingthatcounts@gmail.com

cap m: mata drop  _display_matrix_as_table()

capture prog drop uirt_sx2
program define uirt_sx2, rclass
version 10
syntax [varlist] [, MINFreq(numlist >0) bins(numlist integer >=1)]
	
	if("`e(cmd)'" != "uirt"){
		error 301
	}
	else{
	
		m: decimals=(3,4),(0,0),(4,3,3),(4)
		local args `"`0'"'
		if inlist(substr(strtrim(`"`args'"'),1,1),"",",") local args `"*`args'"'
		local postest `"sx2(`args')"'
		
		unab allvars: *
		if("`allvars'"=="`varlist'"){
			local varlist=""
		}
	
		capture confirm matrix e(item_fit_SX2)
		local cached = !_rc
		capture confirm matrix e(sx2_groups)
		local cached = `cached' | !_rc
		local replay = !`cached' | "`varlist'"!="" | "`minfreq'"!="" | "`bins'"!=""
		if `replay' {
			tempname backup
			quietly estimates store `backup'
		}

		capture noisily {
			if `replay' {
				`e(cmdstrip)' `postest' fix(prev used) err(stored) nit(0) tr(0) not noh
			}
			local ng 1
			capture confirm matrix e(sx2_groups)
			if !_rc {
				tempname groups
				matrix `groups'=e(sx2_groups)
				local ng=rowsof(`groups')
			}
			tempname table
			forvalues g=1/`ng' {
				local suffix
				if `ng'>1 {
					local suffix _`g'
					if `groups'[`g',1]<. {
						di as text "Grouping `g'   bins(" `groups'[`g',1] ")"
					}
					else {
						di as text "Grouping `g'   minfreq(" `groups'[`g',2] ")"
					}
				}
				foreach stat in SX2 SX2_exp X2_iS X2_full X2_S {
					local name item_fit_`stat'`suffix'
					matrix `table'=e(`name')
					if colsof(`table')>1 {
						m: _display_matrix_as_table("`table'",decimals)
						return matrix `name' `table'
					}
				}
			}
			if `ng'>1 return matrix sx2_groups `groups'
		}
		local errcode = _rc
		if `replay' {
			quietly estimates restore `backup'
			quietly estimates drop `backup'
		}
		if `errcode' exit `errcode'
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
