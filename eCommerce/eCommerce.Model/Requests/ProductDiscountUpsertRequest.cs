using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text;

namespace eCommerce.Model.Requests
{
    public class ProductDiscountUpsertRequest
    {
        [Required]
        [Range(0, 1)]
        public decimal Discount { get; set; }

        [Required]
        public DateTime ValidFrom { get; set; }

        [Required]
        public DateTime ValidUntil { get; set; }

        [Required]
        public int ProductId { get; set; }
    }
}
