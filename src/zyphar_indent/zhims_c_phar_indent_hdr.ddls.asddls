@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for zphar_indent'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_PHAR_INDENT_HDR
  provider contract transactional_query
  as projection on ZHIMS_I_PHAR_INDENT_HDR
{
      //    @Search.defaultSearchElement: true
      //    @Search.fuzzinessThreshold: 0.7
      //    @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'customerid' }, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Paitentid,
  key Indno,
  key Admid,
      bedno,
      Patname,
      Inddat,
      Indtime,
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' },
      //       additionalBinding: [{ localElement: 'payeruhid', element: 'uhid' , usage: #FILTER }
      //       ]
      //       }]
      //       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      //       @UI.hidden: true
      Paycat,
      payeruhid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EXT_HOS_DOC', element: 'DoctorName' }, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Doctor,
      Nurse,
      Remarks,
      Dept,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_STATUS', element: 'text'},
      distinctValues: true, useForValidation: true
      }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Status,
      Dat,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_MEDICINE_REQUIRE', element: 'text'},
      distinctValues: true, useForValidation: true
      }]
      Medrequired,
      @Semantics.largeObject:{ mimeType: 'Mimetype', fileName: 'Filename',
       contentDispositionPreference: #INLINE }
      Attachment,
      Filename,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      authcheck,
      @Semantics.mimeType: true
      Mimetype,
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
      _child : redirected to composition child ZHIMS_C_PHAR_INDENT_ITM
      //    _association_name // Make association public
}
