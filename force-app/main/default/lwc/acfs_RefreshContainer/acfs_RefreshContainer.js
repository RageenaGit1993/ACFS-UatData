import { LightningElement, api } from 'lwc';

export default class UpdateContainerRecord extends LightningElement {
    @api recordId;

    connectedCallback(){
        setTimeout(() => {
            eval("$A.get('e.force:refreshView').fire();");
       }, 1000); 
    }
}