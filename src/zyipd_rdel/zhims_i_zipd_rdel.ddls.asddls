@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View: IPD Report Delivery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED}
define root view entity ZHIMS_I_ZIPD_RDEL
  as select from zipd_rdel
  //composition of target_data_source_name as _association_name
{
  key service_req_no   as ServiceReqNo,
  key item_no          as ItemNo,
      ipd_addmission   as IpdAddmission,
      investigation    as Investigation,
      service_req_date as ServiceReqDate,
      delivered        as Delivered,
      delivery_date    as DeliveryDate,
      delivery_time    as DeliveryTime,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged  as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged     as Zlastchanged
      //    _association_name // Make association public
}
