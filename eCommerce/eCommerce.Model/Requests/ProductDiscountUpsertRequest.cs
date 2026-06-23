using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class ProductDiscountUpsertRequest
    {
        [Required]
        public int ProductId { get; set; }

        [Required]
        [Range(0, 2)]
        public decimal Discount { get; set; }

        [Required]
        public DateTime ValidFrom {  get; set; }

        [Required]
        public DateTime ValidTo { get; set; }

    }
}
