import { LightningElement, track, api } from 'lwc';
import {loadStyle} from 'lightning/platformResourceLoader'; 
import customStyle from '@salesforce/resourceUrl/fileUploadCustomStyle';

export default class ACFS_FileUploadImproved extends LightningElement {
    @api recordId;
    @api label;
    @api icon;
    @api contentDocumentIds;
    @api allowMultiple;
    @api acceptedFormats;
    @track lstAllFiles = [];
    @track docIds =[];
   
    renderedCallback() {
        Promise.all([
            loadStyle(this, customStyle)
        ]);        
    } 
    
    handleUploadFinished(event) {
        // Get the list of uploaded files
        const lstUploadedFiles = event.detail.files;
        lstUploadedFiles.forEach(fileIterator => this.lstAllFiles.push(fileIterator.name));
        lstUploadedFiles.forEach(fileIterator => this.docIds.push(fileIterator.documentId));
        console.log(this.contentDocumentIds=this.docIds);     
        
       

    }
}