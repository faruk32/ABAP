@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for ZHIMS_I_GYNO_MED'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_GYNO_MED
  as projection on ZHIMS_I_GYNO_MED
{
  key Zuid,
  key OpdBill,
  key Slno,
        @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_molecule_group', element: 'Moleculename'},
       additionalBinding: [{ localElement: 'productstatus', element: 'Productstatus', usage: #RESULT }],
       distinctValues: true
       }]
      Medcinname,
      Productstatus,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_MED_ROUTE', element: 'text'},
        distinctValues: true
        }]
      Route,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_MED_DRUG', element: 'text'},
        distinctValues: true
        }]
      Drup,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_MED_DOSAGE', element: 'text'},
        distinctValues: true
        }]
      Dosage,
      Value,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_MED_DURN', element: 'text'},
        distinctValues: true
        }]
      Duration,
      Zwhen,
//      @UI.multiLineText: true
      Dose,
      @UI.multiLineText: true
      Note,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
       @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_PRESC_GYNO
       
}
