@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View ZHIMS_I_IPD_POSTBILL_DEL_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_DEL_ITEM
  as projection on ZHIMS_I_IPD_POSTBILL_DEL_ITEM
{
  key patient_id,
  key adm_id,
  key itemno,
      @Consumption.valueHelpDefinition: [{ entity.name: 'YVH_POSTBILL_DELBILL_TYPE', entity.element: 'value_low'},
      {distinctValues: true},
      {useForValidation: true} ]

      bill_type,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_ITEM', entity.element: 'mat_des',
             additionalBinding: [
                                      {localElement: 'adm_id', element: 'admid', usage: #FILTER},
                                      {localElement: 'patient_id', element: 'patientid', usage: #FILTER},
                                      {localElement: 'bill_type', element: 'subbilltype', usage: #FILTER},
                                      {localElement: 'matnr', element: 'matnr', usage: #RESULT} ]
             } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      mat_des,
      matnr,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _HDR : redirected to parent ZHIMS_C_IPD_POSTBILL_HD
}
