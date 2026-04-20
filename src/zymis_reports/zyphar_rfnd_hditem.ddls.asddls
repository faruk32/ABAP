@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PHAR REFUND'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZYPHAR_RFND_HDITEM
  as select from ZHIMS_I_zphar_rfnd
  association [1] to ZHIMS_I_PHAR_BILL   as _pharbill on $projection.zrfndBillNo = _pharbill.ZpharBillNo
  association [1] to I_BusinessUserBasic as _Zchngdby on $projection.Zchngdby = _Zchngdby.UserID
  //  association [1] to I_BusinessUserBasic as _Zcreatedby on $projection.Zcreatedby = _Zcreatedby.UserID
{
  key Zrefund, //1
  key zrfndBillNo, //3
  key _phar_rfnd_item.ItemNo,
      //  key _PHAR_RFND_PARTIAL.Itemno             as PARTIALITEM,
      UHID, //4
      ZpatientId,
      ZpatientName, //5
      @Consumption.valueHelpDefinition:
      [{ entity.name: 'zvh_cust_status', entity.element: 'value_low', distinctValues: true,useForValidation: true }]
      @EndUserText.label: 'Customer Status'
      ZcustStatus,
      Zdate, //7
      Ztime,
      _phar_rfnd_item.Drug                  as DRUG,
      _phar_rfnd_item.DRUGDES               as DRUGDES,
      _pharbill.Payername                   as Payername, //6
      _phar_rfnd_item.Batch                 as batch,
      _phar_rfnd_item.ExpDate               as expirydate,
      _phar_rfnd_item.UnitField             as UNIT,
      _phar_rfnd_item.Disc                  as disc,
      //      _PHAR_RFND_PARTIAL.Drugdes            as DRUGDESPART,
      //
      //      _PHAR_RFND_PARTIAL.Unitfield          as UNITPART,
      //      _PHAR_RFND_PARTIAL.Disc               as discPART,
      @Semantics.amount.currencyCode: 'Cuky'
      _phar_rfnd_item.Zrate,
      //      @Semantics.amount.currencyCode: 'Cuky'
      //      _PHAR_RFND_PARTIAL.Zrate              as RATEPART,
      @Semantics.quantity.unitOfMeasure: 'UNIT'
      cast( case when _phar_rfnd_item.RfndQty is not initial and _phar_rfnd_item.alrdy_rfnd_qty is not initial
                          then  _phar_rfnd_item.alrdy_rfnd_qty
                        when _phar_rfnd_item.RfndQty is not initial and _phar_rfnd_item.alrdy_rfnd_qty is initial
                           then  _phar_rfnd_item.RfndQty
                        else 0.0
                  end  as abap.quan(10,2) ) as Refundqty,
      @Semantics.quantity.unitOfMeasure: 'UNIT'
      //      _PHAR_RFND_PARTIAL.Rfndqty            as REFUNDQTYPART,
      cast( case   when _phar_rfnd_item.RfndQty is not initial and _phar_rfnd_item.alrdy_rfnd_qty is not initial
                      then cast(_phar_rfnd_item.alrdy_rfnd_qty as abap.dec( 13, 2 )) * cast(_phar_rfnd_item.Zrate as abap.dec( 13, 2 )) //gross

                      - ( (cast(_phar_rfnd_item.alrdy_rfnd_qty as abap.dec( 13, 2 )) * cast(_phar_rfnd_item.Zrate as abap.dec( 13, 2 ))
                      * (_phar_rfnd_item.Disc / 100) ) ) //discount

                    when _phar_rfnd_item.RfndQty is not initial and _phar_rfnd_item.alrdy_rfnd_qty is initial
                       then  cast(_phar_rfnd_item.RfndQty as abap.dec( 13, 2 )) * cast(_phar_rfnd_item.Zrate as abap.dec( 13, 2 )) // gross

                       - ( (cast(_phar_rfnd_item.RfndQty as abap.dec( 13, 2 )) * cast(_phar_rfnd_item.Zrate as abap.dec( 13, 2 ))
                       * (_phar_rfnd_item.Disc / 100) ) ) // discount

                    else 0.0
              end  as abap.dec( 13,2 ) )    as refundamount, // net amount

      //      _PHAR_RFND_PARTIAL.Amount             as AMOUNTPART,

      //      _PHAR_RFND_PARTIAL.Refunddate         as REFUNDDATEPART,
      ZtranDate, //2
      Zcreatedby,
      //      _PHAR_RFND_PARTIAL.Zcreatedby         as CREATEDPART,
      //      _PHAR_RFND_PARTIAL.Zchngdby           as CHANGEDPART,
      Zchngdby,
      _Zchngdby.PersonFullName              as changedby,

      Cuky,

      _phar_rfnd_item,
      _Zchngdby,
      _pharbill
}
