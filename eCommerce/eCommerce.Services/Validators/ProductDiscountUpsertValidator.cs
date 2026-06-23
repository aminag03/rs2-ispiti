using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class ProductDiscountUpsertValidator : AbstractValidator<ProductDiscountUpsertRequest>
    {
        public ProductDiscountUpsertValidator()
        {
            RuleFor(x => x.ProductId)
                .GreaterThan(0).WithMessage("ProductId is required and must be greater than 0.");
            RuleFor(x => x.Discount).InclusiveBetween(0, 1).WithMessage("Discount must be between 0 and 1."); ;
            RuleFor(x => x.ValidTo).GreaterThan(x => x.ValidFrom).WithMessage("Valid From must be earlier than Valid To."); ;
        }
    }
}
