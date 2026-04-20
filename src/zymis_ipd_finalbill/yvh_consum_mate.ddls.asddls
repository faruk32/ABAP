@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Check Consumable mate for fbill split3'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_CONSUM_MATE
  as select from YVH_NOT_CON_MATE

  association [1] to ZHIMS_I_ZBM_PHARAPP as _con        on  $projection.DrugBatch = _con.Material
                                                        and $projection.payer     = _con.Payercat
                                                        and _con.Payer            is initial

  association [1] to ZHIMS_I_ZBM_PHARAPP as _conpayerid on  $projection.DrugBatch = _conpayerid.Material
                                                        and $projection.payer     = _conpayerid.Payercat
                                                        and $projection.payerid   = _conpayerid.Payer

{
  key ZpatientId,
  key ZpharBillNo,
  key Stlocation,
  key ItmNo,
  key _con.Payer                            as conpayerid,
  key _conpayerid.Payer                     as conpayerid1,
      //  key ExpDt,
      admid,
      payer,
      payerid,
      Payername,
      DrugBatch,
      Drugdes,
      @Semantics.amount.currencyCode: 'cukyfield'
      MRP,
      @Semantics.quantity.unitOfMeasure :'UnitField'
      Zqty,
      @Semantics.amount.currencyCode: 'cukyfield'
      amount,
      @Semantics.amount.currencyCode: 'cukyfield'
      DisAmt,
      @Semantics.amount.currencyCode: 'cukyfield'
      rfndamt,
      @Semantics.quantity.unitOfMeasure :'UnitField'
      RfndQty,
      @Semantics.amount.currencyCode: 'cukyfield'
      //      case when rfndamt is not initial
      //      then (amount - rfndamt)
      //      else amount
      //      end        as AdjAmt,
      AdjAmt,
      CukyField,
      UnitField,
      _con.Approved,
      _conpayerid.Approved                  as approved1,
      cast( case when _conpayerid.Approved is not initial and _con.Approved is not initial
                    then  _conpayerid.Approved
                  when _conpayerid.Approved is initial or _con.Approved is not initial
                     then  _con.Approved
                  when _conpayerid.Approved is not initial or _con.Approved is initial
                     then  _conpayerid.Approved
                  else ''
            end  as abap.char( 10 )) as consumable,
      _con,
      _conpayerid

}


