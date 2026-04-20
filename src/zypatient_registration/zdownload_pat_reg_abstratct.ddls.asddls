@EndUserText.label: 'Patient Registration: Mass Upload'
@Metadata.allowExtensions: true
define abstract entity ZDOWNLOAD_PAT_REG_ABSTRATCT 
{

  zpatient_id       : abap.char(10);
  externalcustomer  : abap.char(10);
  customerid        : abap.char(10);
  zloc_detl         : zloc_detl;
  zvalid_from       : abap.dats;
  zvalid_to         : abap.dats;
  ztitle            : ztitle;
  zfname            : zfname;
  zmname            : zmname;
  zlname            : zlname;
  concatenated_name : abap.char(120);
  concatenated_add  : abap.char(200);
  zmarital_status   : zmarital_status;
  zreligion         : zreligion;
  zdob              : abap.dats;
  zaccu_dob         : abap_boolean;
  zage              : zage;
  zage_unit         : zage_unit;
  zethnicity        : zethnicity;
  zblood_grp        : zblood_group;
  zgender           : zgender;
  zpattype          : abap.char(20);
  zaadhar_no        : zaadhar_no;
  zpassport         : zpassport;
  zcard_assgn       : zcard_assgn;
  zreg_typ          : zreg_type;
  zstr_adr          : zstreet_addr;
  zlocality         : zlocality;
  zcity             : zcity;
  zpin_code         : ad_pstcd1;
  zps               : zps;
  zmob              : zphone_no;
  zemail            : zemail;
  ziscontaddr       : abap_boolean;
  zcstr_adr         : zstreet_addr;
  zclocality        : zlocality;
  zccity            : zcity;
  zcpin_code        : zpin_code;
  zcps              : zps;
  zcphone_no        : zphone_no;
  zcemail           : zemail;
  zisofcaddr        : abap_boolean;
  zostr_adr         : zstreet_addr;
  zolocality        : zlocality;
  zocity            : zcity;
  zopin_code        : zpin_code;
  zops              : zps;
  zophone_no        : zphone_no;
  zoemail           : zemail;
  zernam            : syuname;
  zerdat            : sydate;
  ztime             : syuzeit;
  zpoststatus       : zpoststatus;
  zlcllastchanged   : abp_locinst_lastchange_tstmpl;
  zlastchanged      : abp_lastchange_tstmpl;
}
