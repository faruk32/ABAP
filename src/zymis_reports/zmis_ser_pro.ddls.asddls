@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS Service Provided'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZMIS_SER_PRO
  as select from zhims_i_zipd_spr_item as _spr
    inner join   ZHIMS_I_PATIENT_REG   as pat_reg on pat_reg.customerid = _spr.Patientid
    inner join   ZC_Userlocation       as uloc    on uloc.user_cb           = $session.user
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
  association [1] to ZHIMS_I_IPD_ADM     as _adm       on  $projection.AdmId = _adm.adm_id
  association [1] to I_BusinessUserBasic as _createdby on  $projection.Zcreatedby = _createdby.UserID
  association [1] to zfinalbillhead      as _billhead  on  $projection.Matgrp =  _billhead.mtart
                                                       and _billhead.billhead != 'OPERATION CHARGES'

{
  key _spr.Patientid, //2
  key _spr.AdmId, //1
  key _spr.Sprno, //8
      @EndUserText.label: 'Effective Date'
  key _spr.Zdate,
  key _spr.Slno,
      pat_reg.concatenated_name as patname,    //3
      @Consumption.valueHelpDefinition: [
          { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
          ]
      pat_reg.zloc_detl         as Location,
      _adm.adm_under            as doctorname, //4
      _billhead.subbillhead     as billhead, //5
      _spr._parent.Ztime,
      _spr.Remark, //9
      @EndUserText.label: 'Service Package Name'
      _spr.Sarvpackage, //6
      _spr.Bedno, //7
      _spr.Matnr, //11
      _spr.QuanField,
      _spr.Sarvpackage          as servicename, //12
      @Semantics.amount.currencyCode: 'CukyField'
      _spr.Charge, //14
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      _spr.Zqty, //13
      @EndUserText.label: 'Payer Category'
      _spr.Payer,
      @EndUserText.label: 'Payer Name'
      _spr.Payerdes,
      _spr.Bedtyp,
      _spr.Matgrp,
      @Semantics.amount.currencyCode: 'CukyField'
      _spr.Amt, //15
      _spr.CukyField,
      _spr.Zcreatedby,
      _spr.Zcreatedat, //10
      _spr.Zchngdby,
      _spr.Zlcllastchanged,
      _spr.Zlastchanged,
      _createdby.PersonFullName as Createdby, //16
      _adm,
      //      _bed,
      _spr._parent,

      _createdby

}
