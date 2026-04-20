@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Test Transactional process'
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'zpatient_id','customerid' ]
@Search.searchable: true
define root view entity ZHIMS_I_PATIENT_REG

  //  as select from zpatient_reg    as _pat
  as select from ZHIMS_BASIC_PATIENT_REG as _pat //Added on 20.10.2025 for Siliguri Rollout Convert Location Upper Case
    inner join   ZC_Userlocation         as uloc on uloc.user_cb         = $session.user
                                                 and(
                                                   (
                                                     uloc.Location       = _pat.zloc_detl
                                                   )
                                                   or(
                                                     uloc.Location       = ''
                                                     and(
                                                       _pat.zloc_detl    = 'KOLKATA'
                                                       or _pat.zloc_detl = 'SILIGURI'
                                                     )
                                                   )
                                                 )
  composition [0..*] of ZHIMS_I_PATIENT_REG_LOG as _log
{
      @ObjectModel.text.element: [ 'concatenated_name' ]
  key _pat.zpatient_id,
      _pat.externalcustomer,
      @ObjectModel.text.element: [ 'concatenated_name' ]
      _pat.customerid,
      _pat.zloc_detl,
      _pat.zvalid_from,
      _pat.zvalid_to,
      _pat.ztitle,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _pat.zfname,
      _pat.zmname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #MEDIUM
      _pat.zlname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 1
      @Search.ranking: #HIGH
      @EndUserText.label: 'Full Name'
      //concat_with_space( concat_with_space(_pat.zfname, _pat.zmname, 1), _pat.zlname, 1)     as concatenated_name,
      _pat.concatenated_name, //  as concatenated_name,
      _pat.zmarital_status,
      _pat.zreligion,
      _pat.zdob,
      _pat.zaccu_dob,
      _pat.zage,
      _pat.zage_unit,
      _pat.zethnicity,
      _pat.zblood_grp,
      _pat.zgender,
      _pat.zpattype,
      _pat.zcountry,
      _pat.zaadhar_no,
      _pat.zpassport,
      _pat.zcard_assgn,
      _pat.zreg_typ,
      _pat.zstr_adr,
      _pat.zlocality,
      _pat.zcity,
      @EndUserText.label: 'Address'
      concat_with_space( concat_with_space(_pat.zstr_adr, _pat.zlocality, 1), _pat.zcity, 1) as concatenated_add,
      _pat.zpin_code,
      _pat.district,
      _pat.provience,
      _pat.zps,
      _pat.zpoofice,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _pat.zmob,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _pat.zmob2,
      _pat.zemail,
      _pat.ziscontaddr,
      _pat.zcstr_adr,
      _pat.zclocality,
      _pat.zccity,
      _pat.zcpin_code,
      _pat.zcps,
      _pat.zcpoofice,
      _pat.zcphone_no,
      _pat.zcemail,
      _pat.zisofcaddr,
      _pat.zostr_adr,
      _pat.zolocality,
      _pat.zocity,
      _pat.zopin_code,
      _pat.zops,
      _pat.zopoofice,
      _pat.zophone_no,
      _pat.zoemail,
      @Semantics.name.fullName: true
      _pat.zernam,
      _pat.zerdat,
      _pat.ztime,
      _pat.zpoststatus,
      _pat.boolean,
      _pat.attachment,
      _pat.mimetype,
      _pat.filename,
      _pat.ppattachment,
      _pat.ppmimetype,
      _pat.ppfilename,
      _pat.newuhid,

      // Add this new calculated field
      cast( case when _pat.systemuser = 'CB9980000010'
                 then ''   // Do not hide for this user
                 else 'X'  // Hide for everyone else
            end as abap_boolean )                                                            as is_newuhid_hidden,

      @Semantics.user.createdBy: true
      _pat.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      _pat.zcreatedat,
      @Semantics.user.lastChangedBy: true
      _pat.zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      _pat.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      _pat.zlastchanged,
      _log

      //    @Semantics.imageUrl: true
      //      'https://upload.wikimedia.org/wikipedia/commons/3/34/300-300_Logo.png?20231123110433' as img_url
      //      _bloodgroup

}
