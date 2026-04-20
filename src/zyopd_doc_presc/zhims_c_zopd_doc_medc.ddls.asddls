@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for OPD Doctor Medicine'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZOPD_DOC_MEDC as projection on ZHIMS_I_ZOPD_DOC_MEDC
{
    key Opdbill,
    key Slno,
     @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZI_Molecule_group', element: 'Moleculename'},
      distinctValues: true
      }]
    Medcinname,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_MED_ROUTE', element: 'text'},
      distinctValues: true
      }]
    Route,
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
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_MED_WHEN', element: 'text'},
      distinctValues: true
      }]
    Zwhen,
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
    _presc: redirected to parent ZHIMS_C_ZOPD_DOC_PRESC
}
