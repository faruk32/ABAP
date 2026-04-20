@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mis For Pharmacy Refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_PHAR_REFUND
  as select from ZFINAL_PHAR_REFUND
  association [1] to I_BusinessUserBasic as _Zchngdby on $projection.zchangedby = _Zchngdby.UserID
  //as select from ZTF_PHAR_REFUND

{
      //        key Zrefund,
      //        key zrfndBillNo,
      //        key ItemNo,
      //            UHID,
      //            ZpatientId,
      //            ZpatientName,
      //            ZcustStatus,
      //            Zdate,
      //            Ztime,
      //            DRUGDES,
      //            Payername,
      //            UNIT,
      //            disc,
      //            @Semantics.quantity.unitOfMeasure: 'UNIT'
      //            Refundqty,
      //            @Semantics.amount.currencyCode: 'Cuky'
      //            Zrate,
      //            refundamount,
      //            ZtranDate,
      //            Zcreatedby,
      //            Zchngdby,
      //            changedby,
      //
      //            Cuky,
      //            /* Associations */
      //            _pharbill,
      //            _phar_rfnd_item,
      //            _Zchngdby
  key UHID,
  key zrfndBillNo,
  key AdmId,
  key ItmNo,
  key Stlocation,
  key zrefund,
      ZtranDate,
      ZpatientName,
      Payername,
      ZpatientId,
      Zdate,
      quan_field,
      cuky_field,
      DrugBatch,
      DRUGDES,
      @Semantics.quantity.unitOfMeasure: 'quan_field'
      Refundqty,
      Matkl,
      Batch,
      ExpDt,
      @Semantics.amount.currencyCode: 'cuky_field'
      Zrate,
      disc,
      @Semantics.amount.currencyCode: 'cuky_field'
      refundamount,
      changedby as zchangedby,
      _Zchngdby.PersonFullName as changedby,
      /* Associations */
      _rfnditem,
      _rfndpart


}
where
  refundamount > 0
