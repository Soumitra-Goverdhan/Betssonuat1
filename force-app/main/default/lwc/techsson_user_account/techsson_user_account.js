import { LightningElement,wire,api,track } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecord } from 'lightning/uiRecordApi';
import { updateRecord } from "lightning/uiRecordApi";
import fetchUserAccount from "@salesforce/apex/Techsson_UserAccount_SVC.fetchUserAccount";
import updateContactRecord from "@salesforce/apex/Techsson_UserAccount_SVC.updateUserAccount";
import ID_FIELD from "@salesforce/schema/Contact.Id";
import VALUE_SEGMENT_FIELD from "@salesforce/schema/Contact.Value_Segment__c";
import PRODUCT_SEGEMNT_FIELD from "@salesforce/schema/Contact.Product_Segment__c";
import CUSTOMER_GUID_FIELD from "@salesforce/schema/Contact.customerGuid__c";
import { RefreshEvent } from 'lightning/refresh';
const GET_FIELDS = [ID_FIELD,VALUE_SEGMENT_FIELD,PRODUCT_SEGEMNT_FIELD,CUSTOMER_GUID_FIELD];
export default class Techsson_user_account extends LightningElement {
  @api recordId;
  @track userAccount;
  @track updateState = false;
  @track contactInSync = false;
  @track showSpinner = true;
  @track hasError = false;
  @track contactFound = false;
  @wire(getRecord, {recordId: "$recordId",fields: GET_FIELDS})wiredRecord({ error, data }) {
    if (error) {
      let message = "Unknown error";
      if (Array.isArray(error.body)) {
        message = error.body.map((e) => e.message).join(", ");
      } else if (typeof error.body.message === "string") {
        message = error.body.message;
      }
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error loading contact",
          message,
          variant: "error",
        }),
      );
    } else if (data) {
      this.contact = data;
      if(!this.contactInSync){
        if(this.contact.fields.customerGuid__c.value != null){
          fetchUserAccount({ customerId: this.contact.fields.customerGuid__c.value})
          .then((result) => {
              this.userAccount = (result !== null) ? JSON.parse(result) : undefined;
              if(this.userAccount.statusCode >= 200 && this.userAccount.statusCode <= 204){
                this.contactInSync=this.userAccount.isInSync;
                if(this.userAccount.isInSync === false)this.updateState = false;
                this.contactFound=true; 
                this.hasError=false;
              }else{
                  this.contactFound=false;
                  this.hasError=true;
              }
              this.showSpinner=false;
              console.log('####this.userAccount.isInSync######'+this.userAccount.isInSync);
          })
          .catch((error) => {
            this.showSpinner=false;
            this.hasError=true;
          });
        }else{
          this.contactFound=false;
          this.hasError=false;
          this.showSpinner=false;
        }
        
      }    
    }
  }
  contactUpdate() {
    this.updateState = true;
    this.showSpinner=true;
    this.userAccount.con.Id=this.recordId;
    console.log('####JSON.stringify(this.userAccount.con)######'+JSON.stringify(this.userAccount.con));
    updateContactRecord({ JSON_Contact:JSON.stringify(this.userAccount.con)}).then((result) => {
      this.contactInSync=true;
      this.showSpinner=false;
      this.dispatchEvent(new ShowToastEvent({title: "Success",message: "Contact updated",variant: "success",}),); 
      this.dispatchEvent(new RefreshEvent());
    }).catch((error) => {
      this.showSpinner=false;
      this.dispatchEvent(new ShowToastEvent({title: "Error updating record",message: error.body.message,variant: "error",}),);
    });
  }
  /* No in use
  updateContact() {
      this.updateState = true; 
      // Create the recordInput object
      const fields = {};
      fields[ID_FIELD.fieldApiName] = this.recordId;
      fields[VALUE_SEGMENT_FIELD.fieldApiName] = this.userAccount.con.Value_Segment__c;
      fields[PRODUCT_SEGEMNT_FIELD.fieldApiName] =this.userAccount.con.Product_Segment__c;
      fields['User_Account_Status__c'] =this.userAccount.con.User_Account_Status__c;

      const recordInput = { fields };
       
      updateRecord(recordInput)
        .then(() => {
          this.contactInSync=true;
          this.dispatchEvent(new ShowToastEvent({title: "Success",message: "Contact updated",variant: "success",}),);         
        })
        .catch((error) => {
          this.dispatchEvent(
            new ShowToastEvent({title: "Error updating record",message: error.body.message,variant: "error",}),);
        });
  }
  */
}