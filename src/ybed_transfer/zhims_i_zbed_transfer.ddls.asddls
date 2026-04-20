@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: Bed Transfer'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZBED_TRANSFER
  as select from zbed_transfer
  //composition of target_data_source_name as _association_name
{
  key adm_id           as AdmId,
  key patient_id       as PatientId,
  key itm_no           as ItmNo,
      full_name        as FullName,
      adm_date         as AdmDate,
      adm_time         as AdmTime,
      assgned_bedid    as AssgnedBedid,
      assgned_bed_type as AssgnedBedType,
      assgned_frm_dt   as AssgnedFrmDt,
      assgned_frm_tm   as AssgnedFrmTm,
      trnsfrd_bedid    as TrnsfrdBedid,
      trnsfrd_bed_type as TrnsfrdBedType,
      trnsfrd_on_dt    as TrnsfrdOnDt,
      trnsfrd_on_tm    as TrnsfrdOnTm,
      @Semantics.user.createdBy: true
      zcreatedby       as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat       as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby         as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged  as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged     as Zlastchanged
      //      @Semantics.imageUrl: true
      //      'https://upload.wikimedia.org/wikipedia/commons/3/34/300-300_Logo.png?20231123110433' as img_url
}
