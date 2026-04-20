@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Final bill list details (Split 3)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_FBILL_LIST_III
  as select from YFBILL_LIST_III     as bill_III
  //  association [*] to ZSUM_CON_AMT          as _consum on
  //
  //                                                          $projection.adm_id = _consum.admid
  //
  //  association [*] to ZSUM_RCPT_AMT         as _rcpt   on  $projection.patient_id = _rcpt.finalpid
  //                                                      and $projection.adm_id     = _rcpt.admissionno
  //  association [*] to ZSUM_RFND_AMT         as _rfnd   on  $projection.patient_id = _rfnd.finalpid
  //                                                      and $projection.adm_id     = _rfnd.adm_id
  //  association [*] to zipd_adm              as _adm    on  $projection.patient_id = _adm.patient_id
  //                                                      and $projection.adm_id     = _adm.adm_id
  //  **************************************
  //  Siliguri rollout location wise fiteration added on 30.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = bill_III.patient_id
  //*************************************************
  association [*] to ZHIMS_I_IPD_DISCHARGE as _disch on $projection.adm_id = _disch.Zadmissionid
{
      //  key   patient_id,
      //  key   ipd_bill,
      //  key   adm_id,
      //        patname,
      //        _adm.payer       as payercat,
      //        _adm.payeruhid   as payer,
      //        status,
      //        @UI.hidden: true
      //        salesorder,
      //        case when salesorder is not initial
      //        then 'POST'
      //        else ''
      //        end              as post,
      //        @Semantics.amount.currencyCode: 'cukyfield'
      //         _consum.grossAmt as GrossAmt,
      //        @Semantics.amount.currencyCode: 'cukyfield'
      //         _consum.discAmt  as DiscAmt,
      //
      //        @Semantics.amount.currencyCode: 'cukyfield'
      //        case when _consum.discAmt is not initial
      //        then ( _consum.grossAmt - _consum.discAmt )
      //        else _consum.grossAmt
      //        end              as NetAmt,
      //        //        ( _consum.grossAmt - _consum.discAmt ) as NetAmt,
      //
      //        @Semantics.amount.currencyCode: 'cukyfield'
      //        _rcpt.rcptAmt,
      //        @Semantics.amount.currencyCode: 'cukyfield'
      //        _rfnd.rfndAmt,
      //
      //        //        @Semantics.amount.currencyCode: 'cukyfield'
      //        //        ( amount - znet_amt ) as NetAmt,
      //
      //        //        cast(
      //        //        case when _rcpt.rcptAmt is not initial and _consum.discAmt is not initial and _rfnd.rfndAmt is not initial
      //        //        then ( ( _consum.grossAmt - _consum.discAmt ) - ( _rcpt.rcptAmt + _rfnd.rfndAmt ) )
      //        //        when  _consum.discAmt is not initial
      //        //        then ( _consum.grossAmt - _consum.discAmt )
      //        //        else _consum.grossAmt
      //        //        end
      //        //        as abap.curr( 15, 2 ) )                as DueAmt,
      //
      //        @Semantics.amount.currencyCode: 'cukyfield'
      //        case when _rfnd.rfndAmt is not initial
      //        then ( ( _consum.grossAmt - _consum.discAmt ) - ( _rcpt.rcptAmt + _rfnd.rfndAmt ) )
      //        when _rcpt.rcptAmt is not initial
      //        then ( _consum.grossAmt - _consum.discAmt ) - _rcpt.rcptAmt
      //        when _consum.discAmt is not initial
      //        then _consum.grossAmt - _consum.discAmt
      //        else _consum.grossAmt
      //        end              as DueAmt,
      //
      //        _consum.CukyField,
      //        _disch.Zdate     as Disdate,
      //        _disch,
      //        _consum,
      //        _rcpt,
      //        _rfnd,
      //        _adm


  key bill_III.patient_id,
  key bill_III.ipd_bill,
  key bill_III.adm_id,
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @UI.selectionField: [{ position: 100 }]
      @EndUserText.label: 'Location'
      pat_reg.zloc_detl,
      bill_III.patientname,
      bill_III.payer,
      bill_III.payerCat,
      @UI.hidden: true
      bill_III.status,
      @UI.hidden: true
      bill_III.poststatus,
      bill_III.post,
      @Semantics.amount.currencyCode : 'CukyField'
      bill_III.GrossAmt,
      @Semantics.amount.currencyCode : 'CukyField'
      bill_III.DiscAmt,
      @Semantics.amount.currencyCode : 'CukyField'
      bill_III.NetAmt,
      @Semantics.amount.currencyCode : 'CukyField'
      bill_III.rcptAmt,
      @Semantics.amount.currencyCode : 'CukyField'
      bill_III.pharrfndamt,
      @Semantics.amount.currencyCode : 'CukyField'
      bill_III.rfndamt,
      @Semantics.amount.currencyCode : 'CukyField'
      bill_III.DueAmt,
      bill_III.checkbill,
      @UI.hidden: true
      bill_III.CukyField,
      _disch.Zdate as Disdate,
      _disch
}
where
  bill_III.status = 'FINAL'
