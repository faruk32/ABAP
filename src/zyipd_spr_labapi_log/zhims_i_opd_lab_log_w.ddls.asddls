@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Wrapper CDS for Type Cast'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_OPD_LAB_LOG_W
  as select from zspr_api_log
{
  key adm_id                               as AdmId,
  key patientid                            as Patientid,
  key cast(sprno      as abap.char( 10 ) ) as Sprno,
  key zdate                                as Zdate,
      ztime                                as Ztime,
      url                                  as Url,
      json                                 as Json,
      flag                                 as Flag,
      
      system_date                          as SystemDate,
      system_time                          as SystemTime,
      statuscode,
      responsetext,
      zcreatedby                           as Zcreatedby,
      zcreatedat                           as Zcreatedat,
      zchngdby                             as Zchngdby,
      zlcllastchanged                      as Zlcllastchanged,
      zlastchanged                         as Zlastchanged
}
