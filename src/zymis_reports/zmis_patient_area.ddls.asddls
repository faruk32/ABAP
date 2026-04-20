@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'REPORT ON PATIENT AREA'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_PATIENT_AREA
  as select from ZTF_PATIENT_AREA

{
  key customerid,
  key opd_ipd_id,
  key payeruhid,
      BILL_DATE,
      patient_type,
      pin_code,
      cast( case when location = 'KOLKATA'
                               then  'KL01'
                             when location = 'SILIGURI'
                             then 'SL01'
                             else ''
                       end  as abap.char( 8 ) ) as Plant


}
