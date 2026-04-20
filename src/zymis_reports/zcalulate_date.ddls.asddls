@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Calculate no of days'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZCALULATE_DATE
  as select from zipd_discharge
{
  key zadmissionid,
  key zpatientid,
  key zdischargeid,
  zpatientname,
  bedid,
  admdt,
  zgender ,
  zdischargedesc,
  zdate,
  ztime 
} 
