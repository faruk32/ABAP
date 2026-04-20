@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Final bill list details (Split 4)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_FBILL_LIST_IV
  as select from ZTF_FBILL_LIST_IV   as bill_IV
  //  **************************************
  //  Siliguri rollout location wise fiteration added on 30.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = bill_IV.patientId
  //*************************************************
  association [*] to ZHIMS_I_IPD_DISCHARGE as _disch on $projection.admno = _disch.Zadmissionid
{
  key bill_IV.patientId,
  key bill_IV.admno,
  key bill_IV.fbillno,
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @UI.selectionField: [{ position: 100 }]
      @EndUserText.label: 'Location'
      pat_reg.zloc_detl,
      bill_IV.fbilldt,
      bill_IV.patientname,
      bill_IV.payer,
      bill_IV.payerCat,
      bill_IV.status,
      bill_IV.icu,
      bill_IV.daycare,
      bill_IV.icubcharge,
      bill_IV.icuisorm,
      bill_IV.isoicurm,
      bill_IV.rgeneral,
      bill_IV.rexec,
      bill_IV.rdouble,
      bill_IV.singel,
      bill_IV.pvtisorm,
      bill_IV.isoward,
      bill_IV.icuward,
      bill_IV.hduward,
      bill_IV.generalward,
      bill_IV.angio1,
      bill_IV.privateroom,
      bill_IV.semipriroom,
      bill_IV.gyne,
      bill_IV.pediaICU,
      bill_IV.paediaWard,
      bill_IV.icuLv1,
      bill_IV.icuLv3,
      bill_IV.iciburn,
      bill_IV.icuLv2,
      bill_IV.neonatal,
      bill_IV.suiteroom,
      bill_IV.wardiso,
      _disch.Zdate as Disdate,
      _disch
}
where
      bill_IV.status  = 'FINAL'
  and bill_IV.fbilldt > '20250701'
