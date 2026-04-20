@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption for Pre orders'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZYPRE_C_ORDERS
  as projection on ZYPRE_I_ORDERS
{
      @UI.hidden: true
  key Zuuid,
      @UI.hidden: true
  key AdmId,
       @UI.hidden: true
  key sid, 
      PatientId,
      DrugNm,
      DrugInd,
      Dose,
      Route,
      Site,
      Freq,
      Sign,
      Date2,
      Time2,
      /* Associations */
      _dialysis : redirected to parent ZYPRE_C_DIALYSIS
}
