@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Final Bill List Split- V'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_FBILL_LIST_V
  as select from zipd_fbill_hdr      as bill_V
  //  **************************************
  //  Siliguri rollout location wise fiteration added on 30.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = bill_V.patient_id
  //*************************************************
  association [*] to zmis_due_list as _due on  $projection.adm_id = _due.AdmId
  association [1] to zipd_adm      as _adm on  $projection.patient_id = _adm.patient_id
                                           and $projection.adm_id     = _adm.adm_id
{
  key bill_V.patient_id,
  key bill_V.ipd_bill,
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @UI.selectionField: [{ position: 100 }]
      @EndUserText.label: 'Location'
      pat_reg.zloc_detl,
      bill_V.status,
      bill_V.adm_id,
      bill_V.patname,
      @Semantics.amount.currencyCode : 'cuky'
      case when bill_V.finalfilename is not initial
      then cast(bill_V.amount as abap.dec( 13, 2 ))
      else 0
      end as dueamount,
      @UI.hidden: true
      bill_V.finalfilename,
      //      misprodue as amount,
      @Semantics.amount.currencyCode : 'cuky'
      case when bill_V.finalfilename is not initial
      then  cast( bill_V.afterd_net_amount as  abap.dec( 13, 2 ) )
      else 0
      end as finalamt,
      //      _due.NetAmt as finalamt,
      @UI.hidden: true
      bill_V.cuky,
      _adm.payer,
      _adm.payeruhid,
      _due,
      _adm
}
where
      bill_V.disward_flag is not initial
  and bill_V.status       <> 'FINAL'
