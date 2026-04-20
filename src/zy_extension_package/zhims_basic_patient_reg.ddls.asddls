@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic CDS For Patient Registration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_BASIC_PATIENT_REG
  as select from zpatient_reg
{
  key zpatient_id,
      externalcustomer,
      customerid,
      //      zloc_detl         as ZlocDetl,
      case  when zloc_detl = 'Kolkata' then
      'KOLKATA' else zloc_detl end                                        as zloc_detl,
      zvalid_from,
      zvalid_to,
      ztitle,
      zfname,
      zmname,
      zlname,
      concat_with_space( concat_with_space(zfname, zmname, 1), zlname, 1) as concatenated_name,
      concatenated_add,
      zmarital_status,
      zreligion,
      zdob,
      zaccu_dob,
      zage,
      zage_unit,
      zethnicity,
      zblood_grp,
      zgender,
      zpattype,
      zcountry,
      zaadhar_no,
      zpassport,
      zcard_assgn,
      zreg_typ,
      zstr_adr,
      zlocality,
      zcity,
      zpin_code,
      district,
      provience,
      zps,
      zpoofice,
      zmob,
      zmob2,
      zemail,
      ziscontaddr,
      zcstr_adr,
      zclocality,
      zccity,
      zcpin_code,
      zcps,
      zcpoofice,
      zcphone_no,
      zcemail,
      zisofcaddr,
      zostr_adr,
      zolocality,
      zocity,
      zopin_code,
      zops,
      zopoofice,
      zophone_no,
      zoemail,
      zernam,
      zerdat,
      ztime,
      zpoststatus,
      boolean,
      attachment,
      mimetype,
      filename,
      ppattachment,
      ppmimetype,
      ppfilename,
      $session.user as systemuser,
      newuhid,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged
}
