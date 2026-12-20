*uirt_dif.ado 
*ver 1.1
*2022.03.25
*everythingthatcounts@gmail.com

cap m: mata drop  _display_matrix_as_table()

capture prog drop uirt_dif
program define uirt_dif, rclass
version 10
syntax [varlist] [, CLeargraphs Format(str) Colors(str) tw(str asis)] 
	
	
	if("`e(cmd)'" != "uirt"){
		error 301
	}
	else{
		
		unab allvars: *
		if("`allvars'"=="`varlist'"){
			local varlist="*"
		}
		
		cap mat l  e(dif_results)
		local if_dif_results= _rc==0
		
		if(`if_dif_results' & "`varlist'"=="*"){
			mat temp_results=e(dif_results)
			mat temp_par_GR=e(dif_item_par_GR)
			mat temp_par_GF=e(dif_item_par_GF)
			
		}
		else{
		
			m: st_local("if_not_2_groups",strofreal(cols(st_matrix("e(group_par)"))!=2))
			if(`if_not_2_groups'){
				di as err "DIF analysis can be performed only after fitting a two-group model"
				exit 198
			}
			else{
				if(strlen("`format'")){
					local dif_format=" dif_format(`format')"
				}
				else{
					local dif_format=""
				}
				if(strlen("`colors'")){
					local dif_colors=" dif_colors(`colors')"
				}
				else{
					local dif_colors=""
				}
				if(strlen(`"`tw'"')){
					local dif_tw=" dif_tw("+`"`tw'"'+")"
				}
				else{
					local dif_tw=""
				}
			}

			* e(cmdstrip) puts gr() first. Keep nested ref() and commas in if expressions intact.
			local cmdstrip `"`e(cmdstrip)'"'
			gettoken model options : cmdstrip, parse(",") bind
			gettoken comma options : options, parse(",")
			gettoken group rest : options, bind
			if substr("`group'",1,3)!="gr(" | substr("`group'",-1,1)!=")" {
				display as error "group() missing or malformed in e(cmdstrip)"
				exit 198
			}
			local group = substr("`group'",1,strlen("`group'")-1)
			if !strpos("`group'",",") local group "`group',"
			local cmdstrip `"`model',`group' dif(`varlist')`dif_format'`dif_colors'`dif_tw' `cleargraphs') `rest'"'

			tempname backup
			quietly estimates store `backup'
			capture noisily {
				`cmdstrip' fix(prev used) err(stored) nit(0) tr(0) not noh
				mat temp_results=e(dif_results)
				mat temp_par_GR=e(dif_item_par_GR)
				mat temp_par_GF=e(dif_item_par_GF)
			}
			local errcode = _rc
			quietly estimates restore `backup'
			quietly estimates drop `backup'
			if `errcode' exit `errcode'
		
		}
	
		local ncol_temp=colsof(temp_results)
		if(`ncol_temp'>1){
			m: decimals=(3,3,3,3,3,3,3,3)
			m: _display_matrix_as_table("temp_results",decimals)
			
			return matrix dif_results temp_results
			return matrix dif_item_par_GR temp_par_GR
			return matrix dif_item_par_GF temp_par_GF
		}		
		
	}
	
end


mata
	void _display_matrix_as_table(string scalar matname, real matrix decimals){
		
		matrix_vals=st_matrix(matname)
		
		matrix_coln=st_matrixcolstripe(matname)[.,2]
		matrix_coln=subinstr(matrix_coln,"par","")
		matrix_coln=subinstr(matrix_coln,",","|")
		matrix_coln=subinstr(matrix_coln,"p-value","P>LR")

		col_len  = (colmax( (strlen(strofreal(round(matrix_vals,1))):+decimals:+1 )\strlen(matrix_coln)' ) :+2 )
		
		matrix_rown=st_matrixrowstripe(matname)[.,2]
		col_len1 = min( (79-sum(col_len) , max(strlen(matrix_rown))) )
		matrix_rown=abbrev(matrix_rown,col_len1)
		
		printf("{txt}{hline "+strofreal(col_len1)+"}{c TT}{hline "+strofreal(sum(col_len))+"}\n")
		
		temp_line="{txt}{space "+strofreal(col_len1)+"}{c |}"
		for(c=1;c<=cols(matrix_vals);c++){
			temp_line=temp_line+" "*(col_len[c]-strlen(matrix_coln[c]))+matrix_coln[c]
		}
		temp_line=temp_line+"\n"
		printf(temp_line)
		
		printf("{txt}{hline "+strofreal(col_len1)+"}{c +}{hline "+strofreal(sum(col_len))+"}\n")
	
		for(r=1;r<=rows(matrix_vals);r++){
			temp_line="{txt}"+matrix_rown[r]+" "*(col_len1-strlen(matrix_rown[r]))+"{c |}"
			for(c=1;c<=cols(matrix_vals);c++){
				temp_val=strofreal(matrix_vals[r,c],"%9."+strofreal(decimals[c])+"f")
				temp_line=temp_line+"{res}"+" "*(col_len[c]-strlen(temp_val))+temp_val
			}
			temp_line=temp_line+"\n"
			printf(temp_line)
		}
		
		printf("{txt}{hline "+strofreal(col_len1)+"}{c BT}{hline "+strofreal(sum(col_len))+"}\n")
		
	}
end
