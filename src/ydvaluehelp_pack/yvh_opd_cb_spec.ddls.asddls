@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for clinic booking'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity yvh_opd_cb_spec
  as select from ZHIMS_I_OPD_CTB

{
      @UI.hidden: true
  key Doctorid,
      @UI.hidden: true
  key Zbookdate,
      @UI.hidden: true
  key cast( case when Location is not initial
                         then  Location
                       else  'KOLKATA'
                 end  as abap.char( 20 ) ) as Location,
      //  key uloc.customerid,
      docname,
      spec,
      @UI.hidden: true
      doctype


}
