@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS Report : Patient Medicine Trail'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZMIS_PATIENT_MEDICINE_TRAIL
  as select distinct from ZHIMS_I_PHAR_drug_itm as drug
    inner join            ZHIMS_I_PATIENT_REG   as pat_reg on pat_reg.customerid = drug.patientid
    inner join            ZC_Userlocation       as uloc    on uloc.user_cb           = $session.user
                                                           and(
                                                             (
                                                               uloc.Location         = pat_reg.zloc_detl
                                                             )
                                                             or(
                                                               uloc.Location         = ''
                                                               and pat_reg.zloc_detl = 'KOLKATA'
                                                               or pat_reg.zloc_detl  = 'SILIGURI'
                                                             )
                                                           )
  association [*] to ZHIMS_I_zphar_rfnd_item as _rfnd on  $projection.ZpharBillNo = _rfnd.ZrfndBillNo
                                                      and $projection.Zqty        = _rfnd.MaxRfndQty
                                                      and $projection.Drugdes     = _rfnd.DRUGDES
                                                      and $projection.DrugBatch   = _rfnd.Drug
{

  key     drug.ZpatientId, //1
  key     drug.ZpharBillNo, //4
  key     drug.Stlocation,
  key     drug.ItmNo,
  key     drug.ExpDt,
          @Consumption.valueHelpDefinition: [
                 { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
                 ]
          pat_reg.zloc_detl            as Location,
          drug.patientid,
          drug._pharBill.ZipdPatientId as INPNO, //3
          drug.DrugBatch,
          drug.Batch,
          drug.Drugdes,
          drug.CukyField,
          drug.QuanField,
          @Semantics.amount.currencyCode: 'CukyField'
          drug.Zrate                   as MRP,
          @Semantics.quantity.unitOfMeasure: 'QuanField'
          drug.Zqty                    as Zqty,
          @Semantics.amount.currencyCode: 'CukyField'
          drug.ZnetAmt                 as amount,
          @Semantics.amount.currencyCode: 'CukyField'
          @UI.hidden: true
          drug.ZdiscAmt                as DisAmt,
          @Semantics.amount.currencyCode:'Cuky'
          _rfnd.Amount                 as rfndamt,
          @Semantics.quantity.unitOfMeasure: 'UnitField'
          _rfnd.RfndQty,
          drug._pharBill.ZeffDate      as EffDate,
          drug._pharBill.ZeffTime      as EffTime,
          drug._pharBill.PatName       as PatName,      //2
          drug._pharBill.ZbillSetlmnt  as ZbillSetlmnt, //6
          _rfnd.Cuky,
          _rfnd.UnitField,
          //          _pharBill,
          _rfnd
}
where
      drug._pharBill.ZipdPatientId is not initial
  and drug.ExpDt                   is not initial
  and drug.cancel                  is initial
