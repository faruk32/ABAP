@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Final bill list details (Split 2)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_FBILL_LIST_II
  as select from YFBILL_LIST_II      as bill_II
  //  **************************************
  //  location wise fiteration added on 30.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = bill_II.patientId
  //*************************************************
  association [*] to ZHIMS_I_IPD_DISCHARGE as _disch on
  //  $projection.patientId = _disch.Zpatientid and
  $projection.admno = _disch.Zadmissionid
{
  key bill_II.patientId,
  key bill_II.admno,
  key bill_II.fbillno,
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @UI.selectionField: [{ position: 100 }]
      @EndUserText.label: 'Location'
      pat_reg.zloc_detl,
      bill_II.patientname,
      bill_II.packName,
      bill_II.payer,
      bill_II.payerCat,
      @UI.hidden: true
      bill_II.status,
      @UI.hidden: true
      bill_II.poststatus,
      bill_II.post,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.secamt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.BedCharge,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.InvestCharge,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.pharmacy,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.DocFees,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.implant,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Opcharge,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.EquipCharge,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.OthCharge,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.PharConsum,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Phardpco,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AnnexAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AdmPackAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Misc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.SerPackAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.SrvChg,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.GstValue,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.PharRfnd,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Disc,

      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Beddisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Investdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.pharmacydisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.DocFeesdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.implantdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Opdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Equipdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Othdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.PharConsumedisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Miscdisc,

      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Afbeddisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AfInvestdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Afpharmacydisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AfDocFeesdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.Afimplantdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AfOpdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AfEquipdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AfOthdisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AfPharConsumedisc,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AfMiscdisc,

      @Semantics.amount.currencyCode : 'cuky'
      @UI.hidden: true
      bill_II.grossValue,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.fbillValue,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.AfterdNetAmount,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.bfadmpaidAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.advpaidAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.paidAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.bfadmrfndAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.advRfndAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.RfndAmt,
      @Semantics.amount.currencyCode : 'cuky'
      bill_II.packRate,
      //      @UI.hidden: true
      bill_II.checkbill,
      @UI.hidden: true
      bill_II.mischeck,
      @UI.hidden: true
      bill_II.cuky,
      bill_II.Remarks,
      @Semantics.amount.currencyCode : 'cuky'
      @UI.hidden: true
      bill_II.ConNetAmt,
      @Semantics.amount.currencyCode : 'cuky'
      @UI.hidden: true
      bill_II.recAMT,
      @Semantics.amount.currencyCode : 'cuky'
      //      case when recAMT is not initial
      //      then ( (fbillValue - ConNetAmt) - recAMT )
      //      when ConNetAmt is not initial
      //      then (fbillValue - ConNetAmt)
      //      else fbillValue
      //      end                      as DueAmt,

      //      case when recAMT is not initial
      //      then ( fbillValue - recAMT )
      //      else fbillValue
      //      end          as DueAmt,
      bill_II.DueAmt,

      @UI.hidden: true
      @Semantics.amount.currencyCode : 'cuky'
      case when ( bill_II.ConNetAmt is not initial )
      then (bill_II.fbillValue - bill_II.ConNetAmt)
      else bill_II.fbillValue
      end          as Netvalue,
      _disch.Zdate as Disdate,
      _disch


}
where
  bill_II.status = 'FINAL'
