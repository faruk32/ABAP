@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View  ZHIMS_I_DOC_SIGN'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_DOC_SIGN
  provider contract transactional_query
  as projection on ZHIMS_I_DOC_SIGN
{
      @EndUserText.label: 'Doctor Id'
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorId' },
      additionalBinding: [{ localElement: 'doctorname' ,element: 'DoctorName' , usage: #RESULT }] }]
      @Consumption.filter:{ multipleSelections: false, selectionType: #SINGLE }
  key doctorid,
      @EndUserText.label: 'User Id'
      doctoruserid,
      @EndUserText.label: 'Doctor Name'
      doctorname,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

      contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
      distinctValues: true, useForValidation: true }]
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
      distinctValues: true, useForValidation: true }]
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged
}
