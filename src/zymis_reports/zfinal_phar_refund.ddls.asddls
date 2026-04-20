@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PHARMACY REFUND'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFINAL_PHAR_REFUND
  as select from zphr_drug_itm
  association [*] to ZYPHAR_RFND_HDITEM   as _rfnditem on  $projection.zrfndBillNo = _rfnditem.zrfndBillNo
                                                       and $projection.DrugBatch   = _rfnditem.DRUG
                                                       and $projection.Batch       = _rfnditem.batch
                                                       and $projection.ExpDt       = _rfnditem.expirydate
  association [*] to ZMH_PHAR_REFUND_MAIN as _rfndpart on  $projection.zrfndBillNo = _rfndpart.zrfndBillNo
                                                       and $projection.DrugBatch   = _rfndpart.DRUGPART
                                                       and $projection.Batch       = _rfndpart.batchpart
                                                       and $projection.ExpDt       = _rfndpart.expirydatepart
{
  key zpatient_id                                                        as UHID, // PATIENT ID 4 UHID
  key zphar_bill_no                                                      as zrfndBillNo, // PHARMACY BILL NO 3 zrfndBillNo
  key adm_id                                                             as AdmId,
  key cast( case when _rfndpart.PARTIALITEM is not initial
                          then  concat( 'PART', cast(_rfndpart.PARTIALITEM as abap.char( 20 )) )
                        else   concat( 'ITEM', cast(_rfnditem.ItemNo as abap.char( 20 )) )
                  end  as  abap.char( 120 ) )                            as ItmNo,
  key stlocation                                                         as Stlocation,
  key cast( case when _rfndpart.PARTIALITEM is not initial
                          then  _rfndpart.Zrefund
                        else   _rfnditem.Zrefund
                  end  as  abap.char( 120 ) )                            as zrefund, //REFUND NO 1 Zrefund

      cast( case when _rfndpart.PARTIALITEM is not initial
                           then  _rfndpart.REFUNDDATEPART
                         else  _rfnditem.ZtranDate
                   end  as zdate preserving type )                       as ZtranDate, // REFUND DATE 2 ZtranDate
      cast( case when _rfndpart.PARTIALITEM is not initial
                               then  _rfndpart.ZpatientName
                             else  _rfnditem.ZpatientName
                       end  as abap.char( 120 ) )                        as ZpatientName, // PATIENT NAME 5 ZpatientName
      cast( case when _rfndpart.PARTIALITEM is not initial
                               then  _rfndpart.payername
                             else  _rfnditem.Payername
                       end  as abap.char( 120 ) )                        as Payername, // PAYER NAME 6 Payername
      cast( case when _rfndpart.PARTIALITEM is not initial
              then  _rfndpart.Zdate
            else   _rfnditem.Zdate
      end  as zdate preserving type  )                                   as Zdate, // PHARMACY BILL DATE 7 Zdate
      cast( case when _rfndpart.PARTIALITEM is not initial
                               then  _rfndpart.ZpatientId
                             else  _rfnditem.ZpatientId
                       end  as zadm_id preserving type  )                as ZpatientId, // RETAIL IPD OPD DOC NO 13 ZpatientId
      quan_field,
      cuky_field,
      drug_batch                                                         as DrugBatch,
      drug_des                                                           as DRUGDES, // MATERIAL DESCRIPTION 8 DRUGDES
      @Semantics.quantity.unitOfMeasure: 'quan_field'
      cast( case when _rfndpart.PARTIALITEM is not initial
                         then  _rfndpart.REFUNDQTYPART
                       else  _rfnditem.Refundqty
                 end  as zquanty preserving type )                       as Refundqty, // REFUND QTY 9 Refundqty

      matkl                                                              as Matkl,
      batch                                                              as Batch,
      exp_dt                                                             as ExpDt,
      @Semantics.amount.currencyCode : 'cuky_field'
      zrate                                                              as Zrate, //RATE PER UNIT 10 as Zrate
      _rfnditem,
      zdisc_per                                                          as disc, // DISC 11 disc

      _rfndpart,


      cast( case when _rfndpart.PARTIALITEM is not initial
              then cast( _rfndpart.AMOUNTPART as  abap.dec( 13, 2 ) )
            else  _rfnditem.refundamount
      end  as  abap.dec( 13,2 )  )                                       as refundamount, // REFUND AMOUNT 12  refundamount




      cast( case when _rfndpart.PARTIALITEM is not initial
                           then  _rfndpart.Zchngdby
                         else  _rfnditem.Zchngdby
                   end  as abp_locinst_lastchange_user preserving type ) as changedby // REFUND BY 14 changedby

}
